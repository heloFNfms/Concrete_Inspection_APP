import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'device_detail_screen.dart';

class DeviceListScreen extends StatefulWidget {
  const DeviceListScreen({super.key});

  @override
  State<DeviceListScreen> createState() => _DeviceListScreenState();
}

class _DeviceListScreenState extends State<DeviceListScreen> {
  bool isLoading = false;
  bool isRefreshing = false;
  bool isLoadingMore = false;

  // 设备数据
  List<Map<String, dynamic>> devices = [];
  List<Map<String, dynamic>> deviceGroups = [];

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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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

      final Map<String, dynamic> params = {
        'pageNum': _currentPage,
        'pageSize': _pageSize,
      };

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
        params['beginTime'] = _formatDate(
          _selectedDateRange!.start,
        ).replaceAll('-', '');
        params['endTime'] = _formatDate(
          _selectedDateRange!.end,
        ).replaceAll('-', '');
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

      final response = await _apiService.getDeviceList(
        token,
        params: {'groupOnly': true},
      );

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
    return _buildDeviceListTab();
  }

  // 设备列表页面
  Widget _buildDeviceListTab() {
    return Column(
      children: [
        // 搜索和筛选区域
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF667eea).withValues(alpha: 0.1),
                const Color(0xFF764ba2).withValues(alpha: 0.05),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // 搜索框
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: '搜索设备名称或编码',
                    hintStyle: TextStyle(
                      color: Colors.grey.withValues(alpha: 0.6),
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF667eea),
                      size: 20,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Color(0xFF667eea),
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xFF667eea),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(fontSize: 15, color: Colors.black87),
                  onChanged: (value) => _onSearchChanged(),
                ),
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
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF667eea).withValues(alpha: 0.2),
                          const Color(0xFF764ba2).withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '共 $_totalCount 台设备',
                      style: const TextStyle(
                        color: Color(0xFF667eea),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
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
                      return _buildDeviceCard(devices[index]);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // 构建设备卡片
  Widget _buildDeviceCard(Map<String, dynamic> device) {
    final deviceName = device['deviceName']?.toString() ?? '未知设备';
    final deviceCode = device['deviceCode']?.toString() ?? '';
    final groupName = device['groupName']?.toString() ?? '未分组';
    final oilLevel = device['oilLevel']?.toString() ?? '0';
    final status = device['status']?.toString() ?? '2';
    final createTime = device['createTime']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DeviceDetailScreen(device: device),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 设备名称和状态
                Row(
                  children: [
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
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: _getStatusColor(
                              status,
                            ).withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
                // 创建时间
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      createTime,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(icon, size: 18, color: const Color(0xFF667eea)),
          style: const TextStyle(color: Colors.black87, fontSize: 15),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.date_range, size: 18, color: Color(0xFF667eea)),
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
}
