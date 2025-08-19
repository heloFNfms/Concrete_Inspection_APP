import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';

class DeviceManagementScreen extends StatefulWidget {
  const DeviceManagementScreen({super.key});

  @override
  State<DeviceManagementScreen> createState() => _DeviceManagementScreenState();
}

class _DeviceManagementScreenState extends State<DeviceManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = false;
  bool isRefreshing = false;
  bool isLoadingMore = false;

  // 设备数据
  List<Map<String, dynamic>> devices = [];
  List<Map<String, dynamic>> deviceGroups = [];
  List<Map<String, dynamic>> selectedDevices = [];

  // 搜索和筛选
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = '全部';
  String _selectedGroup = '全部';
  DateTimeRange? _selectedDateRange;

  // 分页
  int _currentPage = 1;
  final int _pageSize = 10;
  int _totalCount = 0;
  bool _hasMoreData = true;
  final ScrollController _scrollController = ScrollController();

  // API服务
  final ApiService _apiService = ApiService();

  // 表单相关
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _deviceNameController = TextEditingController();
  final TextEditingController _deviceCodeController = TextEditingController();
  final TextEditingController _oilLevelController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  String _selectedFormGroup = '';
  bool _isEditing = false;
  String? _editingDeviceId;

  // 分组管理相关
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _groupDescController = TextEditingController();
  final GlobalKey<FormState> _groupFormKey = GlobalKey<FormState>();
  bool _isEditingGroup = false;
  String? _editingGroupId;

  // 用户关联相关
  List<Map<String, dynamic>> allUsers = [];
  List<Map<String, dynamic>> selectedUsers = [];
  String? _currentGroupId;
  String? _currentGroupName;
  bool _isLoadingUsers = false;

  // 设备分配相关
  List<Map<String, dynamic>> allDevicesForAssign = [];
  List<Map<String, dynamic>> selectedDevicesForAssign = [];
  bool _isLoadingDevicesForAssign = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _deviceNameController.dispose();
    _deviceCodeController.dispose();
    _oilLevelController.dispose();
    _longitudeController.dispose();
    _latitudeController.dispose();
    _remarksController.dispose();
    _groupNameController.dispose();
    _groupDescController.dispose();
    super.dispose();
  }

  // 滚动监听
  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore &&
        _hasMoreData) {
      _loadMoreDevices();
    }
  }

  // 加载初始数据
  Future<void> _loadInitialData() async {
    await Future.wait([_loadDevices(), _loadDeviceGroups()]);
  }

  // 获取Token
  Future<String?> _getToken() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.token;
  }

  // 加载设备列表
  Future<void> _loadDevices({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        isRefreshing = true;
        _currentPage = 1;
        _hasMoreData = true;
      });
    } else {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('用户未登录');
      }

      final Map<String, dynamic> params = {'pageNum': _currentPage, 'pageSize': _pageSize};

      // 添加搜索条件
      if (_searchController.text.isNotEmpty) {
        final searchText = _searchController.text.trim();
        // 根据搜索内容的特征判断是搜索设备名称还是设备编码
        if (RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(searchText)) {
          // 如果是字母数字组合，可能是设备编码
          params['deviceCode'] = searchText;
        } else {
          // 否则按设备名称搜索
          params['deviceName'] = searchText;
        }
      }

      // 添加状态筛选
      if (_selectedStatus != '全部') {
        params['status'] = _getStatusCode(_selectedStatus);
      }

      // 添加分组筛选
      if (_selectedGroup != '全部') {
        // 根据分组名称查找对应的分组ID
        final selectedGroupData = deviceGroups.firstWhere(
          (group) => group['groupName'] == _selectedGroup,
          orElse: () => <String, dynamic>{},
        );
        if (selectedGroupData.isNotEmpty &&
            selectedGroupData['groupId'] != null) {
          params['groupId'] = selectedGroupData['groupId'];
        }
      }

      // 添加日期筛选
      if (_selectedDateRange != null) {
        params['beginTime'] = _formatDate(_selectedDateRange!.start).replaceAll('-', '');
        params['endTime'] = _formatDate(_selectedDateRange!.end).replaceAll('-', '');
      }

      final response = await _apiService.getDeviceList(token, params: params);

      if (response['code'] == 200) {
        final newDevices = List<Map<String, dynamic>>.from(
          response['rows'] ?? [],
        );
        setState(() {
          if (isRefresh || _currentPage == 1) {
            devices = newDevices;
          } else {
            devices.addAll(newDevices);
          }
          _totalCount = response['total'] ?? 0;
          _hasMoreData = newDevices.length == _pageSize;
        });
      } else {
        throw Exception(response['msg'] ?? '获取设备列表失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载设备列表失败: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          isRefreshing = false;
        });
      }
    }
  }

  // 加载更多设备
  Future<void> _loadMoreDevices() async {
    if (!_hasMoreData || isLoadingMore) return;

    setState(() {
      isLoadingMore = true;
      _currentPage++;
    });

    await _loadDevices();

    setState(() {
      isLoadingMore = false;
    });
  }

  // 加载设备分组
  Future<void> _loadDeviceGroups() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await _apiService.getDeviceGroups(token);

      if (response['code'] == 200) {
        setState(() {
          deviceGroups = List<Map<String, dynamic>>.from(
            response['rows'] ?? [],
          );
        });
      }
    } catch (e) {
      debugPrint('加载设备分组失败: $e');
    }
  }

  // 添加或编辑设备
  Future<void> _saveDevice() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final deviceData = {
        'deviceName': _deviceNameController.text,
        'deviceCode': _deviceCodeController.text,
        'groupId': _selectedFormGroup,
        'oilLevel': double.tryParse(_oilLevelController.text) ?? 0,
        'longitude': double.tryParse(_longitudeController.text) ?? 0,
        'latitude': double.tryParse(_latitudeController.text) ?? 0,
        'remarks': _remarksController.text,
      };

      final response = _isEditing
          ? await _apiService.updateDevice(token, _editingDeviceId!, deviceData)
          : await _apiService.addDevice(token, deviceData);

      if (response['code'] == 200) {
        Navigator.of(context).pop();
        _clearForm();
        _loadDevices(isRefresh: true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? '设备更新成功' : '设备添加成功')),
        );
      } else {
        throw Exception(response['msg'] ?? '操作失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }

  // 删除设备
  Future<void> _deleteDevice(String deviceId) async {
    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.deleteDevice(token, deviceId);

      if (response['code'] == 200) {
        _loadDevices(isRefresh: true);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('设备删除成功')));
      } else {
        throw Exception(response['msg'] ?? '删除失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
    }
  }

  // 批量删除设备
  Future<void> _batchDeleteDevices() async {
    if (selectedDevices.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请选择要删除的设备')));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除选中的 ${selectedDevices.length} 台设备吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final deviceIds = selectedDevices
          .map((device) => device['deviceId'].toString())
          .toList();

      final response = await _apiService.batchDeleteDevices(token, deviceIds);

      if (response['code'] == 200) {
        setState(() {
          selectedDevices.clear();
        });
        _loadDevices(isRefresh: true);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('批量删除成功')));
      } else {
        throw Exception(response['msg'] ?? '批量删除失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('批量删除失败: $e')));
    }
  }

  // 导出设备数据
  Future<void> _exportDevices() async {
    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.exportDevices(token);

      if (response['code'] == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('导出成功')));
      } else {
        throw Exception(response['msg'] ?? '导出失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('导出失败: $e')));
    }
  }

  // 添加或编辑分组
  Future<void> _saveGroup() async {
    if (!_groupFormKey.currentState!.validate()) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final groupData = {
        'groupName': _groupNameController.text,
        'groupDesc': _groupDescController.text,
      };

      final response = _isEditingGroup
          ? await _apiService.updateDeviceGroup(
              token,
              _editingGroupId!,
              groupData,
            )
          : await _apiService.addDeviceGroup(token, groupData);

      if (response['code'] == 200) {
        Navigator.of(context).pop();
        _clearGroupForm();
        _loadDeviceGroups();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditingGroup ? '分组更新成功' : '分组添加成功')),
        );
      } else {
        throw Exception(response['msg'] ?? '操作失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }

  // 删除分组
  Future<void> _deleteGroup(String groupId) async {
    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.deleteDeviceGroup(token, groupId);

      if (response['code'] == 200) {
        _loadDeviceGroups();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('分组删除成功')));
      } else {
        throw Exception(response['msg'] ?? '删除失败');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
    }
  }

  // 获取状态代码
  String _getStatusCode(String status) {
    switch (status) {
      case '在线':
      case '正常':
        return '1';
      case '故障':
        return '2';
      case '离线':
        return '0';
      case '维护':
        return '3';
      default:
        return '';
    }
  }

  // 获取状态文本
  String _getStatusText(String? status) {
    switch (status) {
      case '1':
        return '在线';
      case '2':
        return '故障';
      case '0':
        return '离线';
      case '3':
        return '维护';
      default:
        return '未知';
    }
  }

  // 获取状态颜色
  Color _getStatusColor(String? status) {
    switch (status) {
      case '1':
        return const Color(0xFF4CAF50); // 在线 - 绿色
      case '2':
        return const Color(0xFFE53935); // 故障 - 红色
      case '0':
        return const Color(0xFF9E9E9E); // 离线 - 灰色
      case '3':
        return const Color(0xFFFF9800); // 维护 - 橙色
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  // 格式化日期
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // 清空表单
  void _clearForm() {
    _deviceNameController.clear();
    _deviceCodeController.clear();
    _oilLevelController.clear();
    _longitudeController.clear();
    _latitudeController.clear();
    _remarksController.clear();
    _selectedFormGroup = '';
    _isEditing = false;
    _editingDeviceId = null;
  }

  // 清空分组表单
  void _clearGroupForm() {
    _groupNameController.clear();
    _groupDescController.clear();
    _isEditingGroup = false;
    _editingGroupId = null;
  }

  // 刷新数据
  Future<void> _refreshData() async {
    await _loadDevices(isRefresh: true);
  }

  // 搜索
  void _onSearchChanged() {
    _currentPage = 1;
    _loadDevices();
  }

  // 筛选状态改变
  void _onStatusFilterChanged(String? status) {
    setState(() {
      _selectedStatus = status ?? '全部';
      _currentPage = 1;
    });
    _loadDevices();
  }

  // 筛选分组改变
  void _onGroupFilterChanged(String? group) {
    setState(() {
      _selectedGroup = group ?? '全部';
      _currentPage = 1;
    });
    _loadDevices();
  }

  // 日期筛选改变
  void _onDateRangeChanged(DateTimeRange? dateRange) {
    setState(() {
      _selectedDateRange = dateRange;
      _currentPage = 1;
    });
    _loadDevices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设备管理'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.devices), text: '设备管理'),
            Tab(icon: Icon(Icons.group_work), text: '分组管理'),
          ],
        ),
        actions: [
          if (_tabController.index == 0) ...[
            if (selectedDevices.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _batchDeleteDevices,
                tooltip: '批量删除',
              ),
            IconButton(
              icon: const Icon(Icons.file_download),
              onPressed: _exportDevices,
              tooltip: '导出数据',
            ),
          ],
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildDeviceManagementTab(), _buildGroupManagementTab()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_tabController.index == 0) {
            _showDeviceForm();
          } else {
            _showGroupForm();
          }
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // 设备管理标签页
  Widget _buildDeviceManagementTab() {
    return Column(
      children: [
        // 搜索和筛选区域
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              // 搜索框
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: '搜索设备名称或编码',
                  prefixIcon: const Icon(Icons.search, color: Colors.blue),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (value) => _onSearchChanged(),
              ),
              const SizedBox(height: 12),
              // 筛选器行
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown(
                      '状态',
                      _selectedStatus,
                      ['全部', '在线', '故障', '离线', '维护'],
                      _onStatusFilterChanged,
                      Icons.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFilterDropdown(
                      '分组',
                      _selectedGroup,
                      [
                        '全部',
                        ...deviceGroups.map(
                          (group) => group['groupName']?.toString() ?? '',
                        ),
                      ].where((name) => name.isNotEmpty).toList(),
                      _onGroupFilterChanged,
                      Icons.group,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // 日期筛选和统计信息
              Row(
                children: [
                  Expanded(child: _buildDateRangeButton()),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '共 $_totalCount 台设备',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 设备列表
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: isLoading && devices.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : devices.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.devices_other, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          '暂无设备数据',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: devices.length + (isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == devices.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return _buildDeviceManagementCard(devices[index]);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // 分组管理标签页
  Widget _buildGroupManagementTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _loadDeviceGroups();
      },
      child: deviceGroups.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_work, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    '暂无分组数据',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: deviceGroups.length,
              itemBuilder: (context, index) {
                return _buildGroupCard(deviceGroups[index]);
              },
            ),
    );
  }

  // 构建设备管理卡片
  Widget _buildDeviceManagementCard(Map<String, dynamic> device) {
    final deviceName = device['deviceName']?.toString() ?? '未知设备';
    final deviceCode = device['deviceCode']?.toString() ?? '';
    final groupName = device['groupName']?.toString() ?? '未分组';
    final oilLevel = device['oilLevel']?.toString() ?? '0';
    final status = device['status']?.toString() ?? '2';
    final createTime = device['createTime']?.toString() ?? '';
    final isSelected = selectedDevices.any(
      (selected) => selected['deviceId'] == device['deviceId'],
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 设备名称、状态和选择框
            Row(
              children: [
                Checkbox(
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        selectedDevices.add(device);
                      } else {
                        selectedDevices.removeWhere(
                          (selected) =>
                              selected['deviceId'] == device['deviceId'],
                        );
                      }
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    deviceName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 设备编号
            Row(
              children: [
                const Icon(Icons.qr_code, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  deviceCode,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 分组和油量
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.group, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        groupName,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.local_gas_station,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$oilLevel%',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 创建时间和操作按钮
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    createTime,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showDeviceForm(device: device),
                      tooltip: '编辑',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDeleteDevice(device),
                      tooltip: '删除',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 构建分组卡片
  Widget _buildGroupCard(Map<String, dynamic> group) {
    final groupName = group['groupName']?.toString() ?? '未知分组';
    final groupDesc = group['groupDesc']?.toString() ?? '';
    final createTime = group['createTime']?.toString() ?? '';
    final groupId = group['groupId']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 分组名称
            Row(
              children: [
                const Icon(Icons.group_work, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    groupName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.people, color: Colors.orange),
                      onPressed: () => _showUserAssignDialog(group),
                      tooltip: '关联用户',
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.devices_other,
                        color: Colors.purple,
                      ),
                      onPressed: () => _showDeviceAssignDialog(group),
                      tooltip: '分配设备',
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showGroupForm(group: group),
                      tooltip: '编辑',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDeleteGroup(group),
                      tooltip: '删除',
                    ),
                  ],
                ),
              ],
            ),
            if (groupDesc.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                groupDesc,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
            const SizedBox(height: 12),
            // 关联用户信息
            FutureBuilder<List<String>>(
              future: _getGroupAssignedUsers(groupId),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final userNames = snapshot.data!;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.blue),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '关联用户: ${userNames.join(', ')}',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const SizedBox.shrink();
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_off,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '暂无关联用户',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
            // 关联设备信息
            FutureBuilder<List<String>>(
              future: _getGroupAssignedDevices(groupId),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final deviceNames = snapshot.data!;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.devices,
                          size: 16,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '关联设备: ${deviceNames.join(', ')}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const SizedBox.shrink();
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.devices_other_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '暂无关联设备',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
            // 创建时间
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  createTime,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 显示设备表单
  void _showDeviceForm({Map<String, dynamic>? device}) {
    if (device != null) {
      _isEditing = true;
      _editingDeviceId = device['deviceId']?.toString();
      _deviceNameController.text = device['deviceName']?.toString() ?? '';
      _deviceCodeController.text = device['deviceCode']?.toString() ?? '';

      // 检查设备的分组是否还存在
      final deviceGroupId = device['groupId']?.toString() ?? '';
      final groupExists = deviceGroups.any(
        (group) => group['groupId']?.toString() == deviceGroupId,
      );

      if (deviceGroupId.isNotEmpty && !groupExists) {
        // 分组已被删除，显示提示并清空分组选择
        _selectedFormGroup = '';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('该设备的分组已经被删除，请重新选择分组'),
              backgroundColor: Colors.orange,
            ),
          );
        });
      } else {
        _selectedFormGroup = deviceGroupId;
      }

      _oilLevelController.text = device['oilLevel']?.toString() ?? '';
      _longitudeController.text = device['longitude']?.toString() ?? '';
      _latitudeController.text = device['latitude']?.toString() ?? '';
      _remarksController.text = device['remarks']?.toString() ?? '';
    } else {
      _clearForm();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isEditing ? '编辑设备' : '添加设备'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _deviceNameController,
                  decoration: const InputDecoration(
                    labelText: '设备名称',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入设备名称';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deviceCodeController,
                  decoration: const InputDecoration(
                    labelText: '设备编号',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入设备编号';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedFormGroup.isEmpty ? null : _selectedFormGroup,
                  decoration: const InputDecoration(
                    labelText: '所属分组',
                    border: OutlineInputBorder(),
                  ),
                  items: deviceGroups.map((group) {
                    return DropdownMenuItem<String>(
                      value: group['groupId']?.toString(),
                      child: Text(group['groupName']?.toString() ?? ''),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFormGroup = value ?? '';
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请选择所属分组';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _oilLevelController,
                  decoration: const InputDecoration(
                    labelText: '油箱油量(%)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入油箱油量';
                    }
                    final level = double.tryParse(value);
                    if (level == null || level < 0 || level > 100) {
                      return '请输入0-100之间的数值';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _longitudeController,
                        decoration: const InputDecoration(
                          labelText: '经度',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _latitudeController,
                        decoration: const InputDecoration(
                          labelText: '纬度',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _remarksController,
                  decoration: const InputDecoration(
                    labelText: '备注',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearForm();
            },
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: _saveDevice,
            child: Text(_isEditing ? '更新' : '添加'),
          ),
        ],
      ),
    );
  }

  // 显示分组表单
  void _showGroupForm({Map<String, dynamic>? group}) {
    if (group != null) {
      _isEditingGroup = true;
      _editingGroupId = group['groupId']?.toString();
      _groupNameController.text = group['groupName']?.toString() ?? '';
      _groupDescController.text = group['groupDesc']?.toString() ?? '';
    } else {
      _clearGroupForm();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isEditingGroup ? '编辑分组' : '添加分组'),
        content: Form(
          key: _groupFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _groupNameController,
                decoration: const InputDecoration(
                  labelText: '分组名称',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入分组名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _groupDescController,
                decoration: const InputDecoration(
                  labelText: '分组描述',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearGroupForm();
            },
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: _saveGroup,
            child: Text(_isEditingGroup ? '更新' : '添加'),
          ),
        ],
      ),
    );
  }

  // 确认删除设备
  void _confirmDeleteDevice(Map<String, dynamic> device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除设备 "${device['deviceName']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteDevice(device['deviceId'].toString());
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 确认删除分组
  void _confirmDeleteGroup(Map<String, dynamic> group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除分组 "${group['groupName']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteGroup(group['groupId'].toString());
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 构建筛选下拉框
  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(icon, size: 16, color: Colors.blue),
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          items: options.map((String option) {
            return DropdownMenuItem<String>(value: option, child: Text(option));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // 构建日期范围按钮
  Widget _buildDateRangeButton() {
    return InkWell(
      onTap: () async {
        final DateTimeRange? picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          initialDateRange: _selectedDateRange,
        );
        if (picked != null) {
          _onDateRangeChanged(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.date_range, size: 16, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _selectedDateRange == null
                    ? '选择日期范围'
                    : '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            if (_selectedDateRange != null)
              GestureDetector(
                onTap: () => _onDateRangeChanged(null),
                child: const Icon(Icons.clear, size: 16, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  // 显示用户关联对话框
  void _showUserAssignDialog(Map<String, dynamic> group) {
    _currentGroupId = group['groupId']?.toString();
    _currentGroupName = group['groupName']?.toString();
    selectedUsers.clear();
    bool _hasLoadedData = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) {
          // 只在第一次构建时加载数据
          if (!_hasLoadedData) {
            _hasLoadedData = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadAllUsers(dialogSetState);
              _loadSelectedUsers(dialogSetState);
            });
          }

          return AlertDialog(
            title: Text('关联用户 - ${_currentGroupName}'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                children: [
                  // 搜索框
                  TextField(
                    decoration: const InputDecoration(
                      labelText: '搜索用户',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      // 实现搜索逻辑
                    },
                  ),
                  const SizedBox(height: 16),
                  // 用户列表
                  Expanded(
                    child: _isLoadingUsers
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                            itemCount: allUsers.length,
                            itemBuilder: (context, index) {
                              final user = allUsers[index];
                              final isSelected = selectedUsers.any(
                                (selected) =>
                                    selected['userId'] == user['userId'],
                              );
                              return CheckboxListTile(
                                title: Text(user['userName']?.toString() ?? ''),
                                subtitle: Text(
                                  user['phonenumber']?.toString() ?? '',
                                ),
                                value: isSelected,
                                onChanged: (bool? value) {
                                  dialogSetState(() {
                                    if (value == true) {
                                      selectedUsers.add(user);
                                    } else {
                                      selectedUsers.removeWhere(
                                        (selected) =>
                                            selected['userId'] ==
                                            user['userId'],
                                      );
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => _submitUserAssign(),
                child: const Text('确定'),
              ),
            ],
          );
        },
      ),
    );
  }

  // 显示设备分配对话框
  void _showDeviceAssignDialog(Map<String, dynamic> group) {
    _currentGroupId = group['groupId']?.toString();
    _currentGroupName = group['groupName']?.toString();
    selectedDevicesForAssign.clear();
    bool _hasLoadedData = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) {
          // 只在第一次构建时加载数据
          if (!_hasLoadedData) {
            _hasLoadedData = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadAllDevicesForAssign(dialogSetState);
              _loadSelectedDevicesForAssign(dialogSetState);
            });
          }

          return AlertDialog(
            title: Text('分配设备 - ${_currentGroupName}'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                children: [
                  // 搜索框
                  TextField(
                    decoration: const InputDecoration(
                      labelText: '搜索设备',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      // 实现搜索逻辑
                    },
                  ),
                  const SizedBox(height: 16),
                  // 设备列表
                  Expanded(
                    child: _isLoadingDevicesForAssign
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                            itemCount: allDevicesForAssign.length,
                            itemBuilder: (context, index) {
                              final device = allDevicesForAssign[index];
                              final isSelected = selectedDevicesForAssign.any(
                                (selected) =>
                                    selected['deviceId'] == device['deviceId'],
                              );
                              return CheckboxListTile(
                                title: Text(
                                  device['deviceName']?.toString() ?? '',
                                ),
                                subtitle: Text(
                                  '编号: ${device['deviceCode']?.toString() ?? ''}',
                                ),
                                value: isSelected,
                                onChanged: (bool? value) {
                                  dialogSetState(() {
                                    if (value == true) {
                                      selectedDevicesForAssign.add(device);
                                    } else {
                                      selectedDevicesForAssign.removeWhere(
                                        (selected) =>
                                            selected['deviceId'] ==
                                            device['deviceId'],
                                      );
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => _submitDeviceAssign(),
                child: const Text('确定'),
              ),
            ],
          );
        },
      ),
    );
  }

  // 加载所有用户
  Future<void> _loadAllUsers([Function? dialogSetState]) async {
    final setStateFunc = dialogSetState ?? setState;
    if (mounted) {
      setStateFunc(() {
        _isLoadingUsers = true;
      });
    }

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.getUserList(
        token,
        pageSize: 1000, // 获取所有用户
      );

      if (response['code'] == 200) {
        if (mounted) {
          setStateFunc(() {
            allUsers = List<Map<String, dynamic>>.from(response['rows'] ?? []);
          });
        }
      } else {
        throw Exception(response['msg'] ?? '获取用户列表失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载用户列表失败: $e')));
      }
    } finally {
      if (mounted) {
        setStateFunc(() {
          _isLoadingUsers = false;
        });
      }
    }
  }

  // 加载已选择的用户
  Future<void> _loadSelectedUsers([Function? dialogSetState]) async {
    if (_currentGroupId == null) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.getUserGroupList(
        token,
        params: {'groupId': _currentGroupId},
      );

      if (response['code'] == 200) {
        final userGroupList = List<Map<String, dynamic>>.from(
          response['rows'] ?? [],
        );
        final setStateFunc = dialogSetState ?? setState;
        if (mounted) {
          setStateFunc(() {
            selectedUsers = allUsers.where((user) {
              return userGroupList.any((ug) => ug['userId'] == user['userId']);
            }).toList();
          });
        }
      } else {
        throw Exception(response['msg'] ?? '获取已关联用户失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载已关联用户失败: $e')));
      }
    }
  }

  // 获取分组关联的用户列表
  Future<List<String>> _getGroupAssignedUsers(String groupId) async {
    if (groupId.isEmpty) return [];

    try {
      final token = await _getToken();
      if (token == null) return [];

      // 获取用户分组关联列表
      final response = await _apiService.getUserGroupList(
        token,
        params: {'groupId': groupId},
      );

      if (response['code'] == 200) {
        final userGroupList = List<Map<String, dynamic>>.from(
          response['rows'] ?? [],
        );

        // 获取所有用户信息
        final allUsersResponse = await _apiService.getUserList(
          token,
          pageSize: 1000, // 设置较大的页面大小以获取所有用户
        );
        if (allUsersResponse['code'] == 200) {
          final allUsersList = List<Map<String, dynamic>>.from(
            allUsersResponse['rows'] ?? [],
          );

          // 根据userId匹配用户名
          final assignedUserNames = <String>[];
          for (final userGroup in userGroupList) {
            final userId = userGroup['userId'];
            final user = allUsersList.firstWhere(
              (u) => u['userId'] == userId,
              orElse: () => {},
            );
            if (user.isNotEmpty) {
              assignedUserNames.add(user['userName']?.toString() ?? '未知用户');
            }
          }

          return assignedUserNames;
        }
      }
    } catch (e) {
      print('获取分组关联用户失败: $e');
    }

    return [];
  }

  // 获取分组关联的设备列表
  Future<List<String>> _getGroupAssignedDevices(String groupId) async {
    if (groupId.isEmpty) return [];

    try {
      final token = await _getToken();
      if (token == null) return [];

      // 获取所有设备信息
      final response = await _apiService.getDeviceList(
        token,
        params: {'pageSize': '1000'}, // 设置较大的页面大小以获取所有设备
      );

      if (response['code'] == 200) {
        final allDevicesList = List<Map<String, dynamic>>.from(
          response['rows'] ?? [],
        );

        // 筛选出属于当前分组的设备
        final assignedDeviceNames = <String>[];
        for (final device in allDevicesList) {
          final deviceGroupId = device['groupId']?.toString();
          if (deviceGroupId == groupId) {
            final deviceName = device['deviceName']?.toString() ?? '未知设备';
            assignedDeviceNames.add(deviceName);
          }
        }

        return assignedDeviceNames;
      }
    } catch (e) {
      print('获取分组关联设备失败: $e');
    }

    return [];
  }

  // 提交用户关联
  Future<void> _submitUserAssign() async {
    if (_currentGroupId == null) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      // 先删除原有关联
      await _apiService.deleteUserGroupByGroupId(token, _currentGroupId!);

      // 如果有选择的用户，则批量添加
      if (selectedUsers.isNotEmpty) {
        final userGroupList = selectedUsers
            .map(
              (user) => {'userId': user['userId'], 'groupId': _currentGroupId},
            )
            .toList();

        await _apiService.batchSaveUserGroup(token, userGroupList);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('用户关联成功')));

      // 刷新分组列表以更新关联用户显示
      _loadDeviceGroups();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('用户关联失败: $e')));
    }
  }

  // 加载所有设备用于分配
  Future<void> _loadAllDevicesForAssign([Function? dialogSetState]) async {
    final setStateFunc = dialogSetState ?? setState;
    if (mounted) {
      setStateFunc(() {
        _isLoadingDevicesForAssign = true;
      });
    }

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.getDeviceList(
        token,
        params: {
          'pageSize': 1000, // 获取所有设备
        },
      );

      if (response['code'] == 200) {
        if (mounted) {
          setStateFunc(() {
            allDevicesForAssign = List<Map<String, dynamic>>.from(
              response['rows'] ?? [],
            );
          });
        }
      } else {
        throw Exception(response['msg'] ?? '获取设备列表失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载设备列表失败: $e')));
      }
    } finally {
      if (mounted) {
        setStateFunc(() {
          _isLoadingDevicesForAssign = false;
        });
      }
    }
  }

  // 加载已分配的设备
  Future<void> _loadSelectedDevicesForAssign([Function? dialogSetState]) async {
    if (_currentGroupId == null) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final response = await _apiService.getDeviceList(
        token,
        params: {'groupId': _currentGroupId, 'pageSize': 1000},
      );

      if (response['code'] == 200) {
        final setStateFunc = dialogSetState ?? setState;
        if (mounted) {
          setStateFunc(() {
            selectedDevicesForAssign = List<Map<String, dynamic>>.from(
              response['rows'] ?? [],
            );
          });
        }
      } else {
        throw Exception(response['msg'] ?? '获取已分配设备失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载已分配设备失败: $e')));
      }
    }
  }

  // 提交设备分配
  Future<void> _submitDeviceAssign() async {
    if (_currentGroupId == null) return;

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      // 处理设备分配逻辑
      final updatePromises = <Future>[];

      // 处理被移出分组的设备
      for (final device in allDevicesForAssign) {
        final isCurrentlyInGroup =
            device['groupId']?.toString() == _currentGroupId;
        final isSelectedForGroup = selectedDevicesForAssign.any(
          (selected) => selected['deviceId'] == device['deviceId'],
        );

        if (isCurrentlyInGroup && !isSelectedForGroup) {
          // 设备原来在当前分组，但现在不在选中列表中，需要移除分组
          final deviceId = device['deviceId']?.toString();
          if (deviceId != null) {
            final updatedDevice = Map<String, dynamic>.from(device);
            updatedDevice['groupId'] = null;
            updatePromises.add(
              _apiService.updateDevice(token, deviceId, updatedDevice),
            );
          }
        } else if (!isCurrentlyInGroup && isSelectedForGroup) {
          // 设备原来不在当前分组，现在需要添加到当前分组
          final deviceId = device['deviceId']?.toString();
          if (deviceId != null) {
            final updatedDevice = Map<String, dynamic>.from(device);
            updatedDevice['groupId'] = _currentGroupId;
            updatePromises.add(
              _apiService.updateDevice(token, deviceId, updatedDevice),
            );
          }
        }
      }

      // 等待所有更新完成
      if (updatePromises.isNotEmpty) {
        await Future.wait(updatePromises);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('设备分配成功')));

      // 刷新设备列表和分组列表
      _loadDevices();
      _loadDeviceGroups();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('设备分配失败: $e')));
    }
  }
}
