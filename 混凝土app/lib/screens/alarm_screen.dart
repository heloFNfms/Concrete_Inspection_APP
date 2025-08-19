import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../services/api_service.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 查询参数
  Map<String, dynamic> queryParams = {
    'pageNum': 1,
    'pageSize': 10,
    'alarmType': null,
    'alarmLevel': null,
    'alarmContent': '',
    'deviceName': '',
    'status': null,
  };

  // 数据状态
  List<Map<String, dynamic>> alarmList = [];
  bool isLoading = false;
  int total = 0;
  bool showSearch = true;
  List<int> selectedIds = [];

  // 搜索控制器
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _deviceNameController = TextEditingController();

  // 实时报警自动刷新定时器
  Timer? _realTimeTimer;
  static const Duration _refreshInterval = Duration(seconds: 30);

  // 报警类型选项
  final List<Map<String, dynamic>> alarmTypes = [
    {'value': null, 'label': '全部报警类型'},
    {'value': '0', 'label': '设备报警'},
    {'value': '1', 'label': '基桩报警'},
  ];

  // 报警级别选项
  final List<Map<String, dynamic>> alarmLevels = [
    {'value': null, 'label': '全部报警级别'},
    {'value': '0', 'label': '一般'},
    {'value': '1', 'label': '严重'},
    {'value': '2', 'label': '紧急'},
  ];

  // 报警状态选项
  final List<Map<String, dynamic>> alarmStatuses = [
    {'value': null, 'label': '全部状态'},
    {'value': '0', 'label': '未确认'},
    {'value': '1', 'label': '已确认'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // 监听标签页切换
    _tabController.addListener(_onTabChanged);

    // 延迟加载数据，确保AuthProvider已初始化
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAlarmData();
      // 如果当前在实时报警标签页，启动定时器
      if (_tabController.index == 0) {
        _startRealTimeRefresh();
      }
    });
  }

  @override
  void dispose() {
    _realTimeTimer?.cancel();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _contentController.dispose();
    _deviceNameController.dispose();
    super.dispose();
  }

  // 标签页切换监听器
  void _onTabChanged() {
    if (_tabController.index == 0) {
      // 切换到实时报警标签页，启动定时器
      _startRealTimeRefresh();
      // 加载最新的未确认报警
      _loadRealTimeAlarms();
    } else {
      // 切换到历史记录标签页，停止定时器
      _stopRealTimeRefresh();
    }
  }

  // 启动实时报警自动刷新
  void _startRealTimeRefresh() {
    _stopRealTimeRefresh(); // 先停止现有定时器
    _realTimeTimer = Timer.periodic(_refreshInterval, (timer) {
      if (mounted && _tabController.index == 0) {
        _loadRealTimeAlarms();
      }
    });
  }

  // 停止实时报警自动刷新
  void _stopRealTimeRefresh() {
    _realTimeTimer?.cancel();
    _realTimeTimer = null;
  }

  // 加载实时报警数据（只显示未确认的报警）
  Future<void> _loadRealTimeAlarms() async {
    if (!mounted) return;

    // 设置查询参数为未确认状态，按时间倒序
    final realTimeParams = Map<String, dynamic>.from(queryParams);
    realTimeParams['status'] = '0'; // 只显示未确认的报警
    realTimeParams['pageNum'] = 1;
    realTimeParams['pageSize'] = 20; // 实时报警显示更多条目

    await _loadAlarmDataWithParams(realTimeParams);
  }

  // 加载报警数据
  Future<void> _loadAlarmData() async {
    await _loadAlarmDataWithParams(queryParams);
  }

  // 通用的加载报警数据方法
  Future<void> _loadAlarmDataWithParams(Map<String, dynamic> params) async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      // 确保context仍然有效
      if (!mounted) return;

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      // 详细调试信息
      print('=== 报警界面刷新调试信息 ===');
      print('mounted: $mounted');
      print('AuthProvider状态: isLoggedIn=${authProvider.isLoggedIn}');
      print('Token存在: ${token != null}');
      if (token != null) {
        print('Token长度: ${token.length}');
        print(
          'Token前10位: ${token.substring(0, token.length > 10 ? 10 : token.length)}...',
        );
      }
      print('========================');

      if (!authProvider.isLoggedIn || token == null || token.isEmpty) {
        throw Exception('用户未登录或登录已过期，请重新登录');
      }

      // 构建查询参数
      Map<String, String> requestParams = {
        'pageNum': params['pageNum'].toString(),
        'pageSize': params['pageSize'].toString(),
      };

      if (params['alarmType'] != null) {
        requestParams['alarmType'] = params['alarmType'];
      }
      if (params['alarmLevel'] != null) {
        requestParams['alarmLevel'] = params['alarmLevel'];
      }
      if (params['alarmContent']?.isNotEmpty == true) {
        requestParams['alarmContent'] = params['alarmContent'];
      }
      if (params['deviceName']?.isNotEmpty == true) {
        requestParams['deviceName'] = params['deviceName'];
      }
      if (params['status'] != null) {
        requestParams['status'] = params['status'];
      }

      final uri = Uri.parse(
        '${ApiService.baseUrl}/device/alarm/list',
      ).replace(queryParameters: requestParams);

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == 200) {
          final rows = List<Map<String, dynamic>>.from(data['rows'] ?? []);

          // 调试信息：检查alarmLevel字段的类型和值
          if (rows.isNotEmpty) {
            final firstAlarm = rows[0];
            print('=== 报警级别调试 ===');
            print('alarmLevel值: ${firstAlarm['alarmLevel']}');
            print('alarmLevel类型: ${firstAlarm['alarmLevel'].runtimeType}');
            print('转换后文本: ${_getAlarmLevelText(firstAlarm['alarmLevel'])}');
            print('==================');
          }

          setState(() {
            alarmList = rows;
            total = data['total'] ?? 0;
            selectedIds.clear();
          });
        } else {
          throw Exception(data['msg'] ?? '获取数据失败');
        }
      } else {
        throw Exception('网络请求失败');
      }
    } catch (e) {
      print('报警数据加载错误: $e');
      if (mounted) {
        String errorMessage;
        if (e.toString().contains('未登录') || e.toString().contains('登录已过期')) {
          errorMessage = '登录状态异常，请退出应用重新登录';
        } else if (e.toString().contains('网络')) {
          errorMessage = '网络连接失败，请检查网络设置';
        } else {
          errorMessage = '加载失败: $e';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // 搜索
  void _handleSearch() {
    queryParams['pageNum'] = 1;
    queryParams['alarmContent'] = _contentController.text;
    queryParams['deviceName'] = _deviceNameController.text;
    _loadAlarmData();
  }

  // 重置搜索
  void _resetSearch() {
    setState(() {
      queryParams = {
        'pageNum': 1,
        'pageSize': 10,
        'alarmType': null,
        'alarmLevel': null,
        'alarmContent': '',
        'deviceName': '',
        'status': null,
      };
      _contentController.clear();
      _deviceNameController.clear();
    });
    _loadAlarmData();
  }

  // 分页跳转
  void _goToPage(int page) {
    if (page >= 1 && page <= _getTotalPages()) {
      setState(() {
        queryParams['pageNum'] = page;
      });
      _loadAlarmData();
    }
  }

  // 获取总页数
  int _getTotalPages() {
    return (total / queryParams['pageSize']).ceil();
  }

  // 确认报警
  Future<void> _confirmAlarm(int alarmId) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;
      if (token == null) {
        throw Exception('未登录');
      }

      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/device/alarm/confirm/$alarmId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == 200) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('确认成功')));
          }
          _loadAlarmData();
        } else {
          throw Exception(data['msg'] ?? '确认失败');
        }
      } else {
        throw Exception('网络请求失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('确认失败: $e')));
      }
    }
  }

  // 批量确认报警
  Future<void> _batchConfirmAlarms() async {
    if (selectedIds.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请选择要确认的报警记录')));
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认操作'),
        content: Text('是否确认选中的 ${selectedIds.length} 条报警记录？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final token = authProvider.token;
        if (token == null) {
          throw Exception('未登录');
        }

        // 批量确认
        for (int alarmId in selectedIds) {
          await http.put(
            Uri.parse('${ApiService.baseUrl}/device/alarm/confirm/$alarmId'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          );
        }

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('批量确认成功')));
        }
        _loadAlarmData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('批量确认失败: $e')));
        }
      }
    }
  }

  // 删除报警
  Future<void> _deleteAlarm(int alarmId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('是否确认删除此报警记录？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final token = authProvider.token;
        if (token == null) {
          throw Exception('未登录');
        }

        final response = await http.delete(
          Uri.parse('${ApiService.baseUrl}/device/alarm/$alarmId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['code'] == 200) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('删除成功')));
            }
            _loadAlarmData();
          } else {
            throw Exception(data['msg'] ?? '删除失败');
          }
        } else {
          throw Exception('网络请求失败');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  // 查看报警详情
  void _viewAlarmDetail(Map<String, dynamic> alarm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('报警详情'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('报警ID', alarm['alarmId']?.toString() ?? ''),
              _buildDetailRow(
                '报警类型',
                alarm['alarmType'] == '0' ? '设备报警' : '基桩报警',
              ),
              _buildDetailRow('报警级别', _getAlarmLevelText(alarm['alarmLevel'])),
              _buildDetailRow('报警内容', alarm['alarmContent'] ?? ''),
              _buildDetailRow('报警来源', alarm['sourceName'] ?? ''),
              _buildDetailRow('设备名称', alarm['deviceName'] ?? ''),
              _buildDetailRow('报警时间', _formatDateTime(alarm['alarmTime'])),
              _buildDetailRow('状态', alarm['status'] == '0' ? '未确认' : '已确认'),
              if (alarm['confirmTime'] != null)
                _buildDetailRow('确认时间', _formatDateTime(alarm['confirmTime'])),
              if (alarm['confirmBy'] != null)
                _buildDetailRow('确认人', alarm['confirmBy']),
              if (alarm['remark'] != null)
                _buildDetailRow('备注', alarm['remark']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
          if (alarm['status'] == '0')
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _confirmAlarm(alarm['alarmId']);
              },
              child: const Text('确认'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getAlarmLevelText(dynamic level) {
    if (level == null) return '未知';

    // 将level转换为字符串，处理可能的数字类型
    String levelStr = level.toString().toLowerCase().trim();

    // 处理数字格式
    switch (levelStr) {
      case '0':
      case '0.0':
        return '一般';
      case '1':
      case '1.0':
        return '严重';
      case '2':
      case '2.0':
        return '紧急';
    }

    // 处理中文格式
    switch (levelStr) {
      case '一般':
      case 'general':
      case 'low':
        return '一般';
      case '严重':
      case 'serious':
      case 'medium':
      case 'warning':
        return '严重';
      case '紧急':
      case 'urgent':
      case 'high':
      case 'critical':
      case 'emergency':
        return '紧急';
    }

    // 如果都不匹配，返回原值（可能后端返回了其他格式）
    print('未识别的报警级别: $level (类型: ${level.runtimeType})');
    return level.toString();
  }

  Color _getAlarmLevelColor(dynamic level) {
    if (level == null) return Colors.grey;

    // 将level转换为字符串，处理可能的数字类型
    String levelStr = level.toString().toLowerCase().trim();

    // 处理数字格式
    switch (levelStr) {
      case '0':
      case '0.0':
        return Colors.grey; // 一般级别使用灰色
      case '1':
      case '1.0':
        return Colors.orange; // 严重级别使用橙色
      case '2':
      case '2.0':
        return Colors.red; // 紧急级别使用红色
    }

    // 处理中文格式
    switch (levelStr) {
      case '一般':
      case 'general':
      case 'low':
        return Colors.grey;
      case '严重':
      case 'serious':
      case 'medium':
      case 'warning':
        return Colors.orange;
      case '紧急':
      case 'urgent':
      case 'high':
      case 'critical':
      case 'emergency':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(dynamic dateTime) {
    if (dateTime == null) return '';
    try {
      DateTime dt = DateTime.parse(dateTime.toString());
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('报警管理'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.warning), text: '实时报警'),
            Tab(icon: Icon(Icons.history), text: '历史记录'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(showSearch ? Icons.search_off : Icons.search),
            onPressed: () {
              setState(() {
                showSearch = !showSearch;
              });
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'refresh':
                  _loadAlarmData();
                  break;
                case 'export':
                  // TODO: 实现导出功能
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('导出功能开发中')));
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('刷新'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('导出'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRealTimeTab(), // 实时报警
          _buildHistoryTab(), // 历史记录
        ],
      ),
    );
  }

  Widget _buildAlarmTab() {
    return Column(
      children: [
        // 搜索区域
        if (showSearch) _buildSearchArea(),

        // 操作按钮区域
        _buildActionButtons(),

        // 数据统计信息
        _buildDataStats(),

        // 报警列表
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : alarmList.isEmpty
              ? _buildEmptyState()
              : _buildAlarmList(),
        ),

        // 分页控件
        if (total > 0) _buildPaginationControls(),
      ],
    );
  }

  // 实时报警标签页
  Widget _buildRealTimeTab() {
    return Column(
      children: [
        // 实时报警状态指示器
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.red[50],
          child: Row(
            children: [
              Icon(Icons.circle, color: Colors.red, size: 12),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '实时报警监控中（每30秒自动刷新）',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '未确认: ${alarmList.where((alarm) => alarm['status'] == '0').length}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        // 快速操作按钮
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _loadRealTimeAlarms,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('手动刷新', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: selectedIds.isNotEmpty
                      ? _confirmSelectedAlarms
                      : null,
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: Text(
                    '确认选中(${selectedIds.length})',
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 报警列表
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : alarmList.isEmpty
              ? _buildEmptyState()
              : _buildAlarmList(),
        ),
      ],
    );
  }

  // 历史记录标签页
  Widget _buildHistoryTab() {
    return Column(
      children: [
        // 搜索区域
        if (showSearch) _buildSearchArea(),

        // 操作按钮区域
        _buildActionButtons(),

        // 数据统计信息
        _buildDataStats(),

        // 报警列表
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : alarmList.isEmpty
              ? _buildEmptyState()
              : _buildAlarmList(),
        ),

        // 分页控件
        if (total > 0) _buildPaginationControls(),
      ],
    );
  }

  Widget _buildSearchArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: '搜索报警内容...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _handleSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('搜索'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: queryParams['alarmType'],
                  decoration: const InputDecoration(
                    labelText: '报警类型',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: alarmTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type['value'],
                      child: Text(type['label']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      queryParams['alarmType'] = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: queryParams['alarmLevel'],
                  decoration: const InputDecoration(
                    labelText: '报警级别',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: alarmLevels.map((level) {
                    return DropdownMenuItem<String>(
                      value: level['value'],
                      child: Text(level['label']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      queryParams['alarmLevel'] = value;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _deviceNameController,
                  decoration: const InputDecoration(
                    labelText: '设备名称',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: queryParams['status'],
                  decoration: const InputDecoration(
                    labelText: '报警状态',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: alarmStatuses.map((status) {
                    return DropdownMenuItem<String>(
                      value: status['value'],
                      child: Text(status['label']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      queryParams['status'] = value;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _handleSearch,
                icon: const Icon(Icons.search),
                label: const Text('搜索'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _resetSearch,
                icon: const Icon(Icons.refresh),
                label: const Text('重置'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ElevatedButton.icon(
            onPressed: selectedIds.isNotEmpty ? _batchConfirmAlarms : null,
            icon: const Icon(Icons.check),
            label: const Text('确认报警'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: selectedIds.isNotEmpty
                ? () {
                    // TODO: 实现批量删除
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('批量删除功能开发中')));
                  }
                : null,
            icon: const Icon(Icons.delete),
            label: const Text('批量删除'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataStats() {
    int unconfirmedCount = alarmList
        .where((alarm) => alarm['status'] == '0')
        .length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.warning, color: Colors.red[600]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '共 $total 条记录',
                  style: TextStyle(
                    color: Colors.red[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red[600],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '未确认: $unconfirmedCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '第 ${queryParams['pageNum']} 页，每页 ${queryParams['pageSize']} 条',
                style: TextStyle(color: Colors.red[600], fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            '暂无报警记录',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            '系统中暂无报警记录',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadAlarmData,
            icon: const Icon(Icons.refresh),
            label: const Text('刷新'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alarmList.length,
      itemBuilder: (context, index) {
        final alarm = alarmList[index];
        final isSelected = selectedIds.contains(alarm['alarmId']);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => _viewAlarmDetail(alarm),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: isSelected,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              selectedIds.add(alarm['alarmId']);
                            } else {
                              selectedIds.remove(alarm['alarmId']);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: alarm['alarmType'] == '0'
                                        ? Colors.blue[100]
                                        : Colors.orange[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    alarm['alarmType'] == '0' ? '设备报警' : '基桩报警',
                                    style: TextStyle(
                                      color: alarm['alarmType'] == '0'
                                          ? Colors.blue[800]
                                          : Colors.orange[800],
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getAlarmLevelColor(
                                      alarm['alarmLevel'],
                                    ).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _getAlarmLevelText(alarm['alarmLevel']),
                                    style: TextStyle(
                                      color: _getAlarmLevelColor(
                                        alarm['alarmLevel'],
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: alarm['status'] == '0'
                                        ? Colors.red[100]
                                        : Colors.green[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    alarm['status'] == '0' ? '未确认' : '已确认',
                                    style: TextStyle(
                                      color: alarm['status'] == '0'
                                          ? Colors.red[800]
                                          : Colors.green[800],
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              alarm['alarmContent'] ?? '',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '设备: ${alarm['deviceName'] ?? ''}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '时间: ${_formatDateTime(alarm['alarmTime'])}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (alarm['status'] == '0')
                        TextButton.icon(
                          onPressed: () => _confirmAlarm(alarm['alarmId']),
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('确认'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green,
                          ),
                        ),
                      TextButton.icon(
                        onPressed: () => _viewAlarmDetail(alarm),
                        icon: const Icon(Icons.visibility, size: 16),
                        label: const Text('查看'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.blue,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _deleteAlarm(alarm['alarmId']),
                        icon: const Icon(Icons.delete, size: 16),
                        label: const Text('删除'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaginationControls() {
    final totalPages = _getTotalPages();
    final currentPage = queryParams['pageNum'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Text('共 $totalPages 页', style: const TextStyle(fontSize: 14)),
          const Spacer(),
          IconButton(
            onPressed: currentPage > 1
                ? () => _goToPage(currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '第 $currentPage 页',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          IconButton(
            onPressed: currentPage < totalPages
                ? () => _goToPage(currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  // 确认选中的报警
  Future<void> _confirmSelectedAlarms() async {
    if (selectedIds.isEmpty) return;

    try {
      setState(() {
        isLoading = true;
      });

      // 这里应该调用API确认报警
      // 暂时模拟API调用
      await Future.delayed(const Duration(seconds: 1));

      // 确认成功后，清空选中项并刷新数据
      selectedIds.clear();

      // 根据当前标签页刷新数据
      if (_tabController.index == 0) {
        // 实时报警标签页
        await _loadRealTimeAlarms();
      } else {
        // 历史记录标签页
        await _loadAlarmDataWithParams({
          'pageNum': queryParams['pageNum'],
          'pageSize': queryParams['pageSize'],
          'alarmType': queryParams['alarmType'],
          'alarmLevel': queryParams['alarmLevel'],
          'alarmContent': queryParams['alarmContent'],
          'deviceName': queryParams['deviceName'],
          'status': queryParams['status'],
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('报警确认成功'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('确认报警失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('确认报警失败: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
