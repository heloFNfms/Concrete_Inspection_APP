import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'device_detail_screen.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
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
    _tabController = TabController(length: 3, vsync: this);
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        params['beginTime'] = int.parse(
          _formatDate(_selectedDateRange!.start).replaceAll('-', ''),
        );
        params['endTime'] = int.parse(
          _formatDate(_selectedDateRange!.end).replaceAll('-', ''),
        );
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

    try {
      final token = await _getToken();
      if (token == null) return;

      final Map<String, dynamic> params = {
        'pageNum': _currentPage,
        'pageSize': _pageSize,
      };

      // 添加搜索条件
      if (_searchController.text.isNotEmpty) {
        final searchText = _searchController.text.trim();
        if (RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(searchText)) {
          params['deviceCode'] = searchText;
        } else {
          params['deviceName'] = searchText;
        }
      }

      // 添加状态筛选
      if (_selectedStatus != '全部') {
        params['status'] = _getStatusCode(_selectedStatus);
      }

      // 添加分组筛选
      if (_selectedGroup != '全部') {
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
        params['beginTime'] = int.parse(
          _formatDate(_selectedDateRange!.start).replaceAll('-', ''),
        );
        params['endTime'] = int.parse(
          _formatDate(_selectedDateRange!.end).replaceAll('-', ''),
        );
      }

      final response = await _apiService.getDeviceList(token, params: params);

      if (response['code'] == 200) {
        final newDevices = List<Map<String, dynamic>>.from(
          response['rows'] ?? [],
        );
        setState(() {
          devices.addAll(newDevices);
          _hasMoreData = newDevices.length == _pageSize;
        });
      }
    } catch (e) {
      setState(() {
        _currentPage--; // 回退页码
      });
    } finally {
      setState(() {
        isLoadingMore = false;
      });
    }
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
            Tab(icon: Icon(Icons.list), text: '设备列表'),
            Tab(icon: Icon(Icons.analytics), text: '设备状态'),
            Tab(icon: Icon(Icons.settings), text: '设备配置'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDeviceListTab(),
          _buildDeviceStatusTab(),
          _buildDeviceConfigTab(),
        ],
      ),
    );
  }

  // 设备列表页面
  Widget _buildDeviceListTab() {
    return Column(
      children: [
        // 搜索和筛选区域
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.08),
                spreadRadius: 0,
                blurRadius: 8,
                offset: const Offset(0, 2),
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
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF2196F3),
                  ),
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
                      color: Colors.blue.withValues(alpha: 0.1),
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
          child: isLoading && devices.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _refreshData,
                  child: devices.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: devices.length + (isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == devices.length) {
                              return _buildLoadingMoreIndicator();
                            }
                            final device = devices[index];
                            return _buildDeviceCard(device, index);
                          },
                        ),
                ),
        ),
      ],
    );
  }

  // 筛选下拉框
  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: Colors.blue),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // 日期范围选择按钮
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
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.date_range, color: Colors.blue, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _selectedDateRange == null
                    ? '选择日期范围'
                    : '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.black,
                ),
              ),
            ),
            if (_selectedDateRange != null)
              GestureDetector(
                onTap: () => _onDateRangeChanged(null),
                child: const Icon(Icons.clear, size: 18, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  // 设备卡片
  Widget _buildDeviceCard(Map<String, dynamic> device, int index) {
    final status = device['status']?.toString() ?? '';
    final statusText = _getStatusText(status);
    final statusColor = _getStatusColor(status);
    final deviceName = device['deviceName']?.toString() ?? '未知设备';
    final deviceCode = device['deviceCode']?.toString() ?? '';
    final groupName = device['groupName']?.toString() ?? '未分组';
    final oilLevel = device['oilLevel']?.toString() ?? '0';
    final createTime = device['createTime']?.toString() ?? '';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: const Color(0xFF000000).withValues(alpha: 0.1),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDeviceDetail(device),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 设备名称和状态
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deviceName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.brown[800],
                          ),
                        ),
                        if (deviceCode.isNotEmpty)
                          Text(
                            '编码: $deviceCode',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: statusColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // 设备信息
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.group,
                      '分组',
                      groupName,
                      const Color(0xFF2196F3),
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.local_gas_station,
                      '油位',
                      '$oilLevel%',
                      const Color(0xFFFF9800),
                    ),
                  ),
                ],
              ),
              if (createTime.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      '创建时间: ${_formatDateTime(createTime)}',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              // 操作按钮
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      '查看详情',
                      Icons.visibility,
                      const Color(0xFF2196F3),
                      () => _showDeviceDetail(device),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      '油量历史',
                      Icons.history,
                      const Color(0xFF4CAF50),
                      () => _showOilHistory(device),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    '更多',
                    Icons.more_horiz,
                    const Color(0xFF757575),
                    () => _showMoreActions(device),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 信息项
  Widget _buildInfoItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '$label: $value',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // 操作按钮
  Widget _buildActionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(text, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // 加载更多指示器
  Widget _buildLoadingMoreIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('加载更多...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // 空状态
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.devices_other, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            '暂无设备数据',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            '请检查筛选条件或联系管理员',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('重新加载'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: const Color(0xFF2196F3).withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }

  // 设备状态页面
  Widget _buildDeviceStatusTab() {
    final normalCount = devices.where((d) => d['status'] == '0').length;
    final faultCount = devices.where((d) => d['status'] == '1').length;
    final offlineCount = devices.where((d) => d['status'] == '2').length;

    // 按分组统计设备数量
    final Map<String, int> groupCounts = {};
    for (final device in devices) {
      final groupName = device['groupName']?.toString() ?? '未分组';
      groupCounts[groupName] = (groupCounts[groupName] ?? 0) + 1;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 状态统计卡片
          const Text(
            '设备状态统计',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildStatusCard(
                '正常设备',
                normalCount.toString(),
                Colors.green,
                Icons.check_circle,
              ),
              _buildStatusCard(
                '故障设备',
                faultCount.toString(),
                Colors.red,
                Icons.error,
              ),
              _buildStatusCard(
                '离线设备',
                offlineCount.toString(),
                Colors.grey,
                Icons.wifi_off,
              ),
              _buildStatusCard(
                '总设备数',
                devices.length.toString(),
                Colors.blue,
                Icons.devices,
              ),
            ],
          ),
          const SizedBox(height: 32),
          // 分组统计
          const Text(
            '分组统计',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (groupCounts.isEmpty)
            const Center(
              child: Text('暂无设备数据', style: TextStyle(color: Colors.grey)),
            )
          else
            ...groupCounts.entries.map(
              (entry) => _buildGroupCard(entry.key, entry.value),
            ),
        ],
      ),
    );
  }

  // 状态卡片
  Widget _buildStatusCard(
    String title,
    String count,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 分组卡片
  Widget _buildGroupCard(String groupName, int count) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.withValues(alpha: 0.1),
          child: const Icon(Icons.group, color: Colors.blue, size: 20),
        ),
        title: Text(
          groupName,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count 台',
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  // 设备配置页面
  Widget _buildDeviceConfigTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '设备配置',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildConfigCard(
            '数据采集频率',
            '设置设备数据采集的时间间隔',
            Icons.schedule,
            Colors.blue,
            () => _showConfigDialog('数据采集频率', '当前: 5分钟'),
          ),
          _buildConfigCard(
            '报警阈值设置',
            '配置各类传感器的报警阈值',
            Icons.warning,
            Colors.orange,
            () => _showConfigDialog('报警阈值设置', '温度: >35°C\n湿度: >80%\n油位: <10%'),
          ),
          _buildConfigCard(
            '网络配置',
            '设置设备网络连接参数',
            Icons.wifi,
            Colors.green,
            () => _showConfigDialog('网络配置', 'WiFi: 已连接\n信号强度: 良好'),
          ),
          _buildConfigCard(
            '设备校准',
            '校准传感器读数精度',
            Icons.tune,
            Colors.purple,
            () => _showConfigDialog('设备校准', '上次校准: 2024-01-15\n状态: 正常'),
          ),
          _buildConfigCard(
            '固件更新',
            '检查并更新设备固件版本',
            Icons.system_update,
            Colors.indigo,
            () => _showConfigDialog('固件更新', '当前版本: v2.1.0\n最新版本: v2.1.0'),
          ),
          _buildConfigCard(
            '设备重启',
            '远程重启选中的设备',
            Icons.restart_alt,
            Colors.red,
            () => _showRestartDialog(),
          ),
        ],
      ),
    );
  }

  // 配置卡片
  Widget _buildConfigCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: const Color(0xFF000000).withValues(alpha: 0.1),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  // 格式化日期时间
  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  // 显示设备详情
  void _showDeviceDetail(Map<String, dynamic> device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeviceDetailScreen(device: device),
      ),
    );
  }

  // 显示油量历史
  void _showOilHistory(Map<String, dynamic> device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${device['deviceName']} - 油量历史'),
        content: const SizedBox(
          width: double.maxFinite,
          height: 300,
          child: Center(child: Text('油量历史数据功能开发中...')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  // 显示更多操作
  void _showMoreActions(Map<String, dynamic> device) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              device['deviceName']?.toString() ?? '设备操作',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.edit, color: Color(0xFF2196F3)),
              title: const Text('编辑设备'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现编辑功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: Color(0xFF4CAF50)),
              title: const Text('查看位置'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现位置查看功能
              },
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt, color: Color(0xFFFF9800)),
              title: const Text('重启设备'),
              onTap: () {
                Navigator.pop(context);
                _showRestartDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Color(0xFFE53935)),
              title: const Text('删除设备'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 实现删除功能
              },
            ),
          ],
        ),
      ),
    );
  }

  // 显示配置对话框
  void _showConfigDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('$title 配置已保存')));
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  // 显示重启对话框
  void _showRestartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('设备重启'),
        content: const Text('确定要重启选中的设备吗？此操作将暂时中断设备连接。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('设备重启指令已发送')));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: const Color(0xFFE53935).withValues(alpha: 0.3),
            ),
            child: const Text('重启'),
          ),
        ],
      ),
    );
  }
}
