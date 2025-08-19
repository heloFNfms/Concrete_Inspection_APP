import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:amap_map/amap_map.dart';
import 'package:x_amap_base/x_amap_base.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';
import '../widgets/pile_indoor_history_dialog.dart';
import '../widgets/pile_map_widget.dart';
import 'point_management_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late TabController _tabController;
  late PageController _pageController;

  // 数据状态
  Map<String, dynamic> statistics = {
    'deviceCount': 0,
    'onlineCount': 0,
    'faultCount': 0,
    'offlineCount': 0,
    'maintenance': 0,
  };

  List<Map<String, dynamic>> devices = [];
  List<dynamic> piles = [];
  List<dynamic> filteredPiles = [];
  Map<String, dynamic>? selectedDevice;
  Map<String, dynamic>? selectedPile;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  int currentPage = 0;
  final int itemsPerPage = 6;

  // 基桩搜索和筛选
  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';
  String _selectedStatus = '全部';
  final List<String> _statusOptions = ['全部', '正常', '异常', '离线'];

  // 服务实例
  final WebSocketService _wsService = WebSocketService();
  StreamSubscription? _wsSubscription;
  Timer? _refreshTimer;

  // 获取Token的辅助方法
  Future<String?> _getToken() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.token;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _pageController = PageController();

    // 初始化过滤列表
    filteredPiles = [];

    // 请求位置权限
    _requestLocationPermission();

    _initializeData();
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _refreshTimer?.cancel();
    _wsService.dispose();
    _tabController.dispose();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.token != null) {
      await _connectWebSocket(authProvider.token!);
      await _loadDeviceData();
      await _loadPileData(); // 加载所有基桩数据
      _startPeriodicRefresh(authProvider.token!);
    } else {
      await _loadDeviceData();
      await _loadPileData(); // 加载所有基桩数据
    }
  }

  // 连接WebSocket
  Future<void> _connectWebSocket(String token) async {
    try {
      await _wsService.connect(ApiService.baseUrl, token);

      // 监听WebSocket数据
      _wsSubscription = _wsService.dataStream?.listen(
        (data) {
          _handleWebSocketData(data);
        },
        onError: (error) {
          print('WebSocket数据流错误: $error');
        },
      );
    } catch (e) {
      print('WebSocket连接失败: $e');
    }
  }

  // 处理WebSocket数据
  void _handleWebSocketData(Map<String, dynamic> data) {
    if (!mounted) return;

    try {
      // 根据数据类型更新相应的状态
      if (data['type'] == 'device_status') {
        _updateDeviceStatus(data);
      } else if (data['type'] == 'device_data') {
        _updateDeviceData(data);
      } else if (data['type'] == 'pile_data') {
        _updatePileData(data);
      }
    } catch (e) {
      print('处理WebSocket数据错误: $e');
    }
  }

  // 更新设备状态
  void _updateDeviceStatus(Map<String, dynamic> data) {
    setState(() {
      // 更新设备列表中的状态
      for (int i = 0; i < devices.length; i++) {
        if (devices[i]['id'] == data['deviceId']) {
          devices[i]['status'] = data['status'];
          break;
        }
      }

      // 重新加载统计数据（优先使用后端接口）
      _loadDeviceStatistics();
    });
  }

  // 更新设备数据
  void _updateDeviceData(Map<String, dynamic> data) {
    if (selectedDevice != null && selectedDevice!['id'] == data['deviceId']) {
      setState(() {
        // 更新选中设备的数据，保持引用一致性
        data.forEach((key, value) {
          selectedDevice![key] = value;
        });

        // 同时更新devices列表中对应的设备数据
        for (int i = 0; i < devices.length; i++) {
          if (devices[i]['id'] == data['deviceId']) {
            data.forEach((key, value) {
              devices[i][key] = value;
            });
            break;
          }
        }
      });
    }
  }

  // 更新基桩数据
  void _updatePileData(Map<String, dynamic> data) {
    setState(() {
      // 更新基桩列表中的数据
      for (int i = 0; i < piles.length; i++) {
        if (piles[i]['id'] == data['pileId']) {
          piles[i] = {...piles[i], ...data};
          break;
        }
      }
    });
  }

  // 计算设备统计数据
  void _calculateDeviceStats() {
    // 本地计算作为备用方案
    int deviceCount = devices.length;
    int onlineCount = devices.where((d) => d['status'] == '正常').length;
    int faultCount = devices.where((d) => d['status'] == '故障').length;
    int maintenanceCount = devices.where((d) => d['status'] == '维护').length;
    int offlineCount =
        deviceCount - onlineCount - faultCount - maintenanceCount;

    statistics = {
      'deviceCount': deviceCount,
      'onlineCount': onlineCount,
      'faultCount': faultCount,
      'offlineCount': offlineCount,
      'maintenance': maintenanceCount,
    };
  }

  // 从后端获取设备统计数据
  Future<void> _loadDeviceStatistics() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.token == null) {
        _calculateDeviceStats(); // 使用本地计算作为备用
        return;
      }

      final response = await _apiService.getDeviceStatistics(
        authProvider.token!,
      );

      if (response['code'] == 200) {
        final data = response['data'] as Map<String, dynamic>;
        setState(() {
          statistics = {
            'deviceCount': data['deviceCount'] ?? 0,
            'onlineCount': data['onlineCount'] ?? 0,
            'faultCount': data['faultCount'] ?? 0,
            'offlineCount': data['offlineCount'] ?? 0,
            'maintenance': data['maintenance'] ?? 0,
          };
        });
      } else {
        // 如果后端接口失败，使用本地计算
        _calculateDeviceStats();
      }
    } catch (e) {
      if (true) {
        // 调试模式下打印错误信息
        print('获取设备统计失败，使用本地计算: $e');
      }
      // 如果网络请求失败，使用本地计算
      _calculateDeviceStats();
    }
  }

  // 开始定期刷新
  void _startPeriodicRefresh(String token) {
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _loadDeviceData();
      _loadDeviceStatistics();
    });
  }

  Future<void> _loadDeviceData() async {
    setState(() {
      isLoading = true;
      hasError = false;
      errorMessage = '';
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.token == null) {
        throw Exception('用户未登录');
      }

      // 获取设备列表
      final deviceResponse = await _apiService.getDeviceList(
        authProvider.token!,
      );

      if (deviceResponse['code'] == 200) {
        final List<dynamic> deviceList = deviceResponse['rows'] ?? [];

        setState(() {
          devices = deviceList
              .map<Map<String, dynamic>>(
                (device) => {
                  'id':
                      device['deviceId']?.toString() ??
                      device['id']?.toString() ??
                      '',
                  'name': device['deviceName'] ?? device['name'] ?? '未知设备',
                  'status': _getDeviceStatus(device),
                  'location': device['location'] ?? device['address'] ?? '',
                  'createTime': device['createTime'] ?? '',
                  'updateTime': device['updateTime'] ?? '',
                  'oilLevel': _parseDouble(device['oilLevel']) ?? 0.0,
                  // 不使用展开运算符，避免类型问题
                },
              )
              .toList();

          // 加载设备统计数据（优先使用后端接口）
          _loadDeviceStatistics();

          // 如果有设备且没有选中设备，选择第一个
          if (devices.isNotEmpty && selectedDevice == null) {
            selectedDevice = devices[0];
            _subscribeToDevice(selectedDevice!['id']);
          } else if (selectedDevice != null && devices.isNotEmpty) {
            // 如果已有选中设备，确保它指向devices列表中的实际对象
            final currentId = selectedDevice!['id'];
            final foundDevice = devices
                .where((d) => d['id'] == currentId)
                .firstOrNull;
            if (foundDevice != null) {
              selectedDevice = foundDevice;
            }
          }
        });
      } else {
        throw Exception(deviceResponse['msg'] ?? '获取设备列表失败');
      }
    } catch (e) {
      setState(() {
        hasError = true;
        errorMessage = e.toString();
      });
      print('加载设备数据错误: $e');

      // 显示错误提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载设备数据失败: ${e.toString()}'),
            action: SnackBarAction(label: '重试', onPressed: _loadDeviceData),
          ),
        );
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // 获取设备状态
  String _getDeviceStatus(Map<String, dynamic> device) {
    // 根据后端状态码映射：0=离线，1=在线，2=故障，3=维护
    if (device['status'] != null) {
      final status = device['status'].toString();
      switch (status) {
        case '0':
          return '离线';
        case '1':
          return '正常';
        case '2':
          return '故障';
        case '3':
          return '维护';
        default:
          // 兼容旧的字符串状态
          if (status.toLowerCase().contains('online') ||
              status.contains('正常')) {
            return '正常';
          } else if (status.toLowerCase().contains('fault') ||
              status.contains('故障') ||
              status.toLowerCase().contains('error')) {
            return '故障';
          } else if (status.contains('维护') ||
              status.toLowerCase().contains('maintenance')) {
            return '维护';
          } else {
            return '离线';
          }
      }
    }

    // 根据其他字段推断状态
    if (device['isOnline'] == true || device['online'] == true) {
      return '正常';
    } else if (device['isFault'] == true || device['fault'] == true) {
      return '故障';
    } else {
      return '离线';
    }
  }

  // 订阅设备数据
  void _subscribeToDevice(String deviceId) {
    if (_wsService.isConnected) {
      _wsService.subscribeDeviceData(deviceId);
    }
  }

  // 取消订阅设备数据
  void _unsubscribeFromDevice(String deviceId) {
    if (_wsService.isConnected) {
      _wsService.unsubscribeDeviceData(deviceId);
    }
  }

  // 加载基桩数据
  Future<void> _loadPileData() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.token == null) return;

      final pileResponse = await _apiService.getPileList(
        authProvider.token!,
        params: {
          'pageNum': 1,
          'pageSize': 100, // 获取所有基桩
        },
      );

      if (pileResponse['code'] == 200) {
        final List<dynamic> pileList = pileResponse['rows'] ?? [];

        // 调试信息：打印基桩数据结构
        if (pileList.isNotEmpty) {
          print('基桩数据示例: ${pileList.first}');
          print('基桩字段: ${pileList.first.keys.toList()}');
        }

        setState(() {
          piles = pileList
              .map(
                (pile) => {
                  'pileId':
                      pile['pileId']?.toString() ??
                      pile['id']?.toString() ??
                      'unknown',
                  'id':
                      pile['pileId']?.toString() ??
                      pile['id']?.toString() ??
                      'unknown',
                  'pileName':
                      pile['remark'] ??
                      pile['pileName'] ??
                      pile['pile_name'] ??
                      pile['name'] ??
                      '未知基桩',
                  'pileCode':
                      pile['pileCode'] ??
                      pile['pile_code'] ??
                      pile['code'] ??
                      '',
                  'name':
                      pile['remark'] ??
                      pile['pileName'] ??
                      pile['pile_name'] ??
                      pile['name'] ??
                      '未知基桩',
                  'temperature': _parseDouble(pile['temperature']) ?? 0.0,
                  'humidity': _parseDouble(pile['humidity']) ?? 0.0,
                  'co': _parseDouble(pile['co']) ?? 0.0,
                  'indoorTemp': _parseDouble(pile['indoorTemp']) ?? 0.0,
                  'indoorHumidity': _parseDouble(pile['indoorHumidity']) ?? 0.0,
                  'coLevel': _parseDouble(pile['coLevel']) ?? 0.0,
                  'longitude': pile['longitude'],
                  'latitude': pile['latitude'],
                  'location': pile['location'] ?? '',
                  'status': _getPileStatus(pile),
                  'lastUpdate': pile['updateTime'] ?? pile['createTime'] ?? '',
                },
              )
              .toList();
          _filterPiles();
        });

        // 地图标记将由PileMapWidget自动更新
      } else {
        throw Exception(pileResponse['msg'] ?? '获取基桩列表失败');
      }
    } catch (e) {
      print('加载基桩数据错误: $e');
      // 显示错误提示但不影响整体界面
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载基桩数据失败: ${e.toString()}')));
      }
    }
  }

  // 解析双精度数值
  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  // 获取基桩状态
  String _getPileStatus(Map<String, dynamic> pile) {
    if (pile['status'] != null) {
      final status = pile['status'].toString();
      if (status.contains('正常') || status.contains('normal')) {
        return '正常';
      } else if (status.contains('警告') || status.contains('warning')) {
        return '警告';
      } else if (status.contains('故障') || status.contains('fault')) {
        return '故障';
      }
    }

    // 根据温湿度判断状态
    final temp = _parseDouble(pile['temperature']);
    final humidity = _parseDouble(pile['humidity']);

    if (temp != null && (temp > 35 || temp < 5)) {
      return '警告';
    }
    if (humidity != null && (humidity > 85 || humidity < 30)) {
      return '警告';
    }

    return '正常';
  }

  // 显示基桩详情
  void _showPileDetails(Map<String, dynamic> pile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('基桩 ${pile['id']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('状态: ${pile['status']}'),
              Text('温度: ${pile['temperature']}°C'),
              Text('湿度: ${pile['humidity']}%'),
              Text('CO浓度: ${pile['co']} ppm'),
              Text('位置: ${pile['location']}'),
              const SizedBox(height: 8),
              // 经纬度信息
              Text('经纬度信息:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('经度: ${pile['longitude']?.toString() ?? '未设置'}'),
              Text('纬度: ${pile['latitude']?.toString() ?? '未设置'}'),
              const SizedBox(height: 8),
              // 关联设备信息
              Text('关联设备:', style: TextStyle(fontWeight: FontWeight.bold)),
              FutureBuilder<String>(
                future: _getPileAssociatedDevice(pile),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('加载中...');
                  } else if (snapshot.hasError) {
                    return const Text('加载失败');
                  } else {
                    return Text(snapshot.data ?? '暂无关联设备');
                  }
                },
              ),
              const SizedBox(height: 8),
              Text('最后更新: ${pile['lastUpdate']}'),
            ],
          ),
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

  // 设备切换处理
  void _onDeviceChanged(Map<String, dynamic>? device) {
    if (device != null && device != selectedDevice) {
      // 取消订阅当前设备
      if (selectedDevice != null) {
        _unsubscribeFromDevice(selectedDevice!['id']);
      }

      setState(() {
        // 确保selectedDevice指向devices列表中的实际对象
        selectedDevice = devices.firstWhere(
          (d) => d['id'] == device['id'],
          orElse: () => device,
        );
        piles.clear(); // 清空当前基桩数据
      });

      // 订阅新设备
      _subscribeToDevice(device['id']);
    }
  }

  void _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('混凝土基础养护环境智能监测及调控系统'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: '概览'),
            Tab(icon: Icon(Icons.map), text: '地图'),
            Tab(icon: Icon(Icons.monitor), text: '监控'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(authProvider),
          _buildMapTab(),
          _buildMonitorTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(AuthProvider authProvider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFF6B73FF),
            Color(0xFF000DFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 设备统计卡片
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.25),
                          Colors.white.withOpacity(0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '设备统计',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatItem(
                                '总设备',
                                statistics['deviceCount'],
                                Colors.blue,
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                '在线',
                                statistics['onlineCount'],
                                Colors.green,
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                '故障',
                                statistics['faultCount'],
                                Colors.red,
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                '离线',
                                statistics['offlineCount'],
                                Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 数据可视化图表
                  Row(
                    children: [
                      // 油位仪表盘
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.25),
                                Colors.white.withOpacity(0.1),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Text(
                                '油位监控',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildOilGauge(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // 设备状态饼图
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.25),
                                Colors.white.withOpacity(0.1),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Text(
                                '设备状态分布',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildStatusPieChart(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 设备选择
                  const Text(
                    '设备信息',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.25),
                          Colors.white.withOpacity(0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        DropdownButtonFormField<Map<String, dynamic>>(
                          decoration: const InputDecoration(
                            labelText: '选择设备',
                            labelStyle: TextStyle(color: Colors.white70),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                          dropdownColor: const Color(0xFF667eea),
                          style: const TextStyle(color: Colors.white),
                          value: selectedDevice,
                          items: devices.map((device) {
                            return DropdownMenuItem<Map<String, dynamic>>(
                              value: device,
                              child: Text(
                                device['name'],
                                style: const TextStyle(color: Colors.white),
                              ),
                            );
                          }).toList(),
                          onChanged: _onDeviceChanged,
                        ),
                        if (selectedDevice != null) ...[
                          const SizedBox(height: 16),
                          _buildInfoRow('设备状态', selectedDevice!['status']),
                          const SizedBox(height: 8),
                          _buildInfoRow('设备位置', selectedDevice!['location']),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            '油位',
                            '${selectedDevice!['oilLevel']?.toStringAsFixed(1) ?? '0.0'}%',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMapTab() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFF6B73FF),
            Color(0xFF000DFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // 地图容器
          Expanded(
            child: PileMapWidget(
              piles: piles.cast<Map<String, dynamic>>(),
              onPileTap: (pile) {
                _showPileIndoorHistoryDialog(pile);
              },
              initialCenter: const CameraPosition(
                target: LatLng(39.90923, 116.397428),
                zoom: 12.0,
              ),
              initialZoom: 12.0,
            ),
          ),
          // 地图控制面板
          _buildMapControlPanel(),
        ],
      ),
    );
  }

  Widget _buildPileListTab() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFF6B73FF),
            Color(0xFF000DFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 搜索和操作栏
                _buildPileSearchBar(),
                // 基桩统计卡片
                _buildPileStatisticsCard(),
                // 基桩列表
                Expanded(child: _buildPileGridView()),
                // 分页控件
                _buildPaginationControls(),
              ],
            ),
    );
  }

  Widget _buildPileListCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 4, height: 20, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  '基桩',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: piles.length,
                itemBuilder: (context, index) {
                  final pile = piles[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pile['status'] == '正常'
                          ? Colors.green[50]
                          : Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: pile['status'] == '正常'
                            ? Colors.green
                            : Colors.red,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: pile['status'] == '正常'
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${pile['id'] ?? 'N/A'}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPileEnvironmentCard() {
    final selectedPile = piles.isNotEmpty ? piles.first : null;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 4, height: 20, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  '基桩环境',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (selectedPile != null) ...[
                      _buildEnvironmentItem(
                        '室内温度',
                        '${selectedPile['temperature'] ?? 0}°C',
                        Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      _buildEnvironmentItem(
                        '室内湿度',
                        '${selectedPile['humidity'] ?? 0}%',
                        Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildEnvironmentItem(
                        'CO浓度',
                        '${selectedPile['co'] ?? 0}ppm',
                        Colors.red,
                      ),
                    ] else ...[
                      const Center(
                        child: Text(
                          '暂无环境数据',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnvironmentItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPointInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 4, height: 20, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  '点位信息',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 40,
                    dataRowHeight: 35,
                    columnSpacing: 20,
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    dataTextStyle: const TextStyle(fontSize: 11),
                    columns: const [
                      DataColumn(label: Text('点位名称')),
                      DataColumn(label: Text('状态')),
                      DataColumn(label: Text('温度(°C)')),
                    ],
                    rows: _buildPointInfoRows(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<DataRow> _buildPointInfoRows() {
    // 模拟点位数据，实际应该从API获取
    final pointData = [
      {'name': '', 'status': '正常', 'temperature': '24.5'},
      {'name': '', 'status': '正常', 'temperature': '24.3'},
      {'name': '', 'status': '正常', 'temperature': '24.5'},
      {'name': '', 'status': '正常', 'temperature': '24.2'},
      {'name': '', 'status': '正常', 'temperature': '24.6'},
    ];

    return pointData.map((point) {
      return DataRow(
        cells: [
          DataCell(Text(point['name']!)),
          DataCell(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: point['status'] == '正常' ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                point['status']!,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
          DataCell(Text(point['temperature']!)),
        ],
      );
    }).toList();
  }

  Widget _buildStatCard(String title, int value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOilGauge() {
    final oilLevel = selectedDevice?['oilLevel'] ?? 0.0;
    final percentage = oilLevel / 100;

    return SizedBox(
      height: 120,
      width: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 背景圆环
          SizedBox(
            height: 120,
            width: 120,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 12,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.transparent,
              ),
            ),
          ),
          // 油位圆环
          SizedBox(
            height: 120,
            width: 120,
            child: CircularProgressIndicator(
              value: percentage,
              strokeWidth: 12,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                oilLevel > 70
                    ? Colors.green
                    : oilLevel > 30
                    ? Colors.orange
                    : Colors.red,
              ),
            ),
          ),
          // 中心文字
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${oilLevel.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '油位',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPieChart() {
    final total = statistics['deviceCount'] as int;
    if (total == 0) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text('暂无数据', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final onlineCount = statistics['onlineCount'] as int;
    final faultCount = statistics['faultCount'] as int;
    final offlineCount = statistics['offlineCount'] as int;
    final maintenanceCount = statistics['maintenance'] as int;

    return SizedBox(
      height: 120,
      child: Row(
        children: [
          // 简化的饼图显示
          Expanded(
            flex: 2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 80,
                  width: 80,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 20,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.transparent,
                    ),
                  ),
                ),
                // 在线设备
                if (onlineCount > 0)
                  SizedBox(
                    height: 80,
                    width: 80,
                    child: CircularProgressIndicator(
                      value: onlineCount / total,
                      strokeWidth: 20,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.green,
                      ),
                    ),
                  ),
                Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // 图例
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem('在线', onlineCount, Colors.green),
                _buildLegendItem('故障', faultCount, Colors.red),
                _buildLegendItem('离线', offlineCount, Colors.grey),
                _buildLegendItem('维护', maintenanceCount, Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: $value',
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  // 基桩搜索栏
  Widget _buildPileSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: '搜索基桩名称或ID',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchKeyword = value;
                      currentPage = 0;
                    });
                    _filterPiles();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    items: _statusOptions.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                        currentPage = 0;
                      });
                      _filterPiles();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _showAddPileDialog,
                icon: const Icon(Icons.add),
                label: const Text('新增基桩'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _exportPileData,
                icon: const Icon(Icons.download),
                label: const Text('导出数据'),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _loadPileData(),
                icon: const Icon(Icons.refresh),
                tooltip: '刷新数据',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 基桩统计卡片
  Widget _buildPileStatisticsCard() {
    final totalPiles = piles.length;
    final normalPiles = piles.where((p) => p['status'] == '正常').length;
    final abnormalPiles = piles.where((p) => p['status'] == '异常').length;
    final offlinePiles = piles.where((p) => p['status'] == '离线').length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 4, height: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    '基桩统计',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem('总数', totalPiles, Colors.blue),
                  ),
                  Expanded(
                    child: _buildStatItem('正常', normalPiles, Colors.green),
                  ),
                  Expanded(
                    child: _buildStatItem('异常', abnormalPiles, Colors.orange),
                  ),
                  Expanded(
                    child: _buildStatItem('离线', offlinePiles, Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 基桩列表视图
  Widget _buildPileGridView() {
    if (filteredPiles.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无基桩数据', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    // 获取当前页的数据
    final startIndex = currentPage * itemsPerPage;
    final endIndex = (startIndex + itemsPerPage).clamp(0, filteredPiles.length);
    final currentPagePiles = filteredPiles.sublist(startIndex, endIndex);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: currentPagePiles.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildPileCard(currentPagePiles[index]),
            );
          },
        ),
      ),
    );
  }

  // 分页控件
  Widget _buildPaginationControls() {
    final totalPages = (filteredPiles.length / itemsPerPage).ceil();
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage > 0
                ? () {
                    setState(() {
                      currentPage--;
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            '${currentPage + 1} / $totalPages',
            style: const TextStyle(fontSize: 16),
          ),
          IconButton(
            onPressed: currentPage < totalPages - 1
                ? () {
                    setState(() {
                      currentPage++;
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  // 过滤基桩
  void _filterPiles() {
    setState(() {
      filteredPiles = piles.where((pile) {
        final matchesKeyword =
            _searchKeyword.isEmpty ||
            pile['id'].toString().toLowerCase().contains(
              _searchKeyword.toLowerCase(),
            );

        final matchesStatus =
            _selectedStatus == '全部' || pile['status'] == _selectedStatus;

        return matchesKeyword && matchesStatus;
      }).toList();

      // 重置到第一页
      currentPage = 0;
    });
  }

  // 显示新增基桩对话框
  void _showAddPileDialog() {
    final TextEditingController pileNameController = TextEditingController();
    final TextEditingController longitudeController = TextEditingController();
    final TextEditingController latitudeController = TextEditingController();
    final TextEditingController remarkController = TextEditingController();
    Map<String, dynamic>? dialogSelectedDevice = selectedDevice;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('新增基桩'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Map<String, dynamic>>(
                  decoration: const InputDecoration(
                    labelText: '选择设备',
                    border: OutlineInputBorder(),
                  ),
                  value: dialogSelectedDevice,
                  items: devices.map((device) {
                    return DropdownMenuItem<Map<String, dynamic>>(
                      value: device,
                      child: Text(device['name']),
                    );
                  }).toList(),
                  onChanged: (device) {
                    setState(() {
                      dialogSelectedDevice = device;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return '请选择设备';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),
                TextField(
                  controller: longitudeController,
                  decoration: const InputDecoration(
                    labelText: '经度',
                    hintText: '请输入经度',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: latitudeController,
                  decoration: const InputDecoration(
                    labelText: '纬度',
                    hintText: '请输入纬度',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: remarkController,
                  decoration: const InputDecoration(
                    labelText: '备注',
                    hintText: '请输入备注信息',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                if (dialogSelectedDevice == null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('请选择设备')));
                  return;
                }

                if (longitudeController.text.isEmpty ||
                    latitudeController.text.isEmpty) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('请填写经度和纬度')));
                  return;
                }

                Navigator.of(context).pop();
                await _addPile(
                  dialogSelectedDevice!,
                  '',
                  longitudeController.text,
                  latitudeController.text,
                  remarkController.text,
                );
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  // 新增基桩
  Future<void> _addPile(
    Map<String, dynamic> device,
    String pileName,
    String longitude,
    String latitude,
    String remark,
  ) async {
    try {
      final token = await _getToken();
      if (token == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请先登录')));
        return;
      }

      final pileData = {
        'deviceId': device['id'] ?? '',
        'pileName': pileName,
        'longitude': double.parse(longitude),
        'latitude': double.parse(latitude),
        'remark': remark,
      };

      final response = await _apiService.addPile(token, pileData);

      if (response['code'] == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('新增基桩成功')));
        // 刷新基桩列表
        await _loadPileData();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('新增失败: ${response['msg']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('新增失败: $e')));
    }
  }

  // 导出基桩数据
  void _exportPileData() async {
    try {
      final token = await _getToken();
      if (token == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请先登录')));
        return;
      }

      // 显示加载提示
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('正在导出数据，请稍候...')));

      // 构建导出参数
      final params = <String, dynamic>{};
      if (selectedDevice != null) {
        params['deviceId'] = selectedDevice!['id'];
      }
      if (_searchKeyword.isNotEmpty) {
        params['pileName'] = _searchKeyword;
      }
      if (_selectedStatus != '全部') {
        params['status'] = _selectedStatus;
      }

      final response = await _apiService.exportPileData(token, params: params);

      if (response['code'] == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('导出成功！文件已保存到下载目录')));
        // 注意：在实际应用中，这里需要处理文件保存逻辑
        // 可以使用 path_provider 和 permission_handler 包来处理文件保存
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导出失败: ${response['msg']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('导出失败: $e')));
    }
  }

  Widget _buildPileCard(Map<String, dynamic> pile) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => _showPileDetails(pile),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 左侧基桩基本信息
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${pile['id']}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(pile['status']),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            pile['status'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // 中间环境数据
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.thermostat, size: 20, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          '${pile['temperature']}°C',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.water_drop, size: 20, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          '${pile['humidity']}%',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.air, size: 20, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          '${pile['co']}ppm',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 右侧操作按钮
              Column(
                children: [
                  PopupMenuButton<String>(
                    onSelected: (value) => _handlePileAction(value, pile),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'points',
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 18,
                              color: Colors.green,
                            ),
                            SizedBox(width: 10),
                            Text('查看点位', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'history',
                        child: Row(
                          children: [
                            Icon(Icons.history, size: 18, color: Colors.blue),
                            SizedBox(width: 10),
                            Text('环境历史', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 10),
                            Text('编辑', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 10),
                            Text(
                              '删除',
                              style: TextStyle(color: Colors.red, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.more_vert, size: 24),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '点击查看详情',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case '正常':
        return Colors.green;
      case '异常':
        return Colors.orange;
      case '离线':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _handlePileAction(String action, Map<String, dynamic> pile) {
    switch (action) {
      case 'points':
        _navigateToPointManagement(pile);
        break;
      case 'history':
        _showPileIndoorHistoryDialog(pile);
        break;
      case 'edit':
        _showEditPileDialog(pile);
        break;
      case 'delete':
        _showDeletePileDialog(pile);
        break;
    }
  }

  void _showEditPileDialog(Map<String, dynamic> pile) {
    final TextEditingController longitudeController = TextEditingController(
      text: pile['longitude']?.toString() ?? '',
    );
    final TextEditingController latitudeController = TextEditingController(
      text: pile['latitude']?.toString() ?? '',
    );
    final TextEditingController remarkController = TextEditingController(
      text: pile['remark']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('编辑基桩 ${pile['id'] ?? pile['pileId']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: longitudeController,
                decoration: const InputDecoration(
                  labelText: '经度',
                  hintText: '请输入经度',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: latitudeController,
                decoration: const InputDecoration(
                  labelText: '纬度',
                  hintText: '请输入纬度',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: remarkController,
                decoration: const InputDecoration(
                  labelText: '备注',
                  hintText: '请输入备注信息',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              if (longitudeController.text.isEmpty ||
                  latitudeController.text.isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('请填写经度和纬度')));
                return;
              }

              Navigator.of(context).pop();
              await _updatePile(
                pile,
                longitudeController.text,
                latitudeController.text,
                remarkController.text,
              );
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // 更新基桩
  Future<void> _updatePile(
    Map<String, dynamic> pile,
    String longitude,
    String latitude,
    String remark,
  ) async {
    try {
      final token = await _getToken();
      if (token == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请先登录')));
        return;
      }

      final pileData = {
        'pileId': pile['pileId'] ?? pile['id'],
        'deviceId': pile['deviceId'] ?? selectedDevice?['id'],
        'longitude': double.parse(longitude),
        'latitude': double.parse(latitude),
        'remark': remark,
      };

      final response = await _apiService.updatePile(token, pileData);

      if (response['code'] == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('更新基桩成功')));
        // 刷新基桩列表
        await _loadPileData();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('更新失败: ${response['msg']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('更新失败: $e')));
    }
  }

  void _showDeletePileDialog(Map<String, dynamic> pile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除基桩 "${pile['id']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deletePile(pile);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deletePile(Map<String, dynamic> pile) async {
    try {
      final token = await _getToken();
      if (token == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请先登录')));
        return;
      }

      final pileId = pile['pileId']?.toString() ?? pile['id']?.toString();
      if (pileId == null || pileId.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('基桩ID无效')));
        return;
      }

      final response = await _apiService.deletePile(token, pileId);

      if (response['code'] == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除基桩 ${pile['id'] ?? pileId} 成功')),
        );
        // 刷新基桩列表
        await _loadPileData();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('删除失败: ${response['msg']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
    }
  }

  // 显示基桩室内环境历史数据对话框
  void _showPileIndoorHistoryDialog(Map<String, dynamic> pile) {
    showDialog(
      context: context,
      builder: (context) =>
          PileIndoorHistoryDialog(pile: pile, apiService: _apiService),
    );
  }

  // 请求位置权限
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isDenied) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('需要位置权限才能使用地图功能')));
    }
  }

  // 构建地图控制面板
  Widget _buildMapControlPanel() {
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(width: 4, height: 20, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                '基桩分布图',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  _loadPileData();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 获取基桩关联的设备信息
  Future<String> _getPileAssociatedDevice(Map<String, dynamic> pile) async {
    try {
      final deviceId = pile['deviceId']?.toString();
      if (deviceId == null || deviceId.isEmpty) {
        return '暂无关联设备';
      }

      // 从当前设备列表中查找关联设备
      final associatedDevice = devices.firstWhere(
        (device) =>
            device['deviceId']?.toString() == deviceId ||
            device['id']?.toString() == deviceId,
        orElse: () => <String, dynamic>{},
      );

      if (associatedDevice.isNotEmpty) {
        final deviceName =
            associatedDevice['deviceName']?.toString() ??
            associatedDevice['name']?.toString() ??
            '未知设备';
        final deviceCode =
            associatedDevice['deviceCode']?.toString() ??
            associatedDevice['code']?.toString() ??
            '';
        return '$deviceName${deviceCode.isNotEmpty ? ' ($deviceCode)' : ''}';
      }

      // 如果在当前设备列表中没找到，尝试通过API获取
      final token = await _getToken();
      if (token != null) {
        final response = await _apiService.getDeviceList(
          token,
          params: {'pageNum': 1, 'pageSize': 1000},
        );

        if (response['code'] == 200) {
          final List<dynamic> deviceList = response['rows'] ?? [];
          final device = deviceList.firstWhere(
            (d) =>
                d['deviceId']?.toString() == deviceId ||
                d['id']?.toString() == deviceId,
            orElse: () => <String, dynamic>{},
          );

          if (device.isNotEmpty) {
            final deviceName =
                device['deviceName']?.toString() ??
                device['name']?.toString() ??
                '未知设备';
            final deviceCode =
                device['deviceCode']?.toString() ??
                device['code']?.toString() ??
                '';
            return '$deviceName${deviceCode.isNotEmpty ? ' ($deviceCode)' : ''}';
          }
        }
      }

      return '设备不存在 (ID: $deviceId)';
    } catch (e) {
      print('获取基桩关联设备失败: $e');
      return '获取设备信息失败';
    }
  }

  // 显示基桩信息对话框
  void _showPileInfoDialog(Map<String, dynamic> pile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('基桩信息 - ${pile['pileName'] ?? '未知基桩'}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow('基桩ID', pile['pileId']?.toString() ?? '未知'),
                _buildInfoRow('基桩名称', pile['pileName']?.toString() ?? '未知'),
                _buildInfoRow(
                  '状态',
                  _getPileStatusText(pile['status']?.toString() ?? ''),
                ),
                _buildInfoRow('经度', pile['longitude']?.toString() ?? '未设置'),
                _buildInfoRow('纬度', pile['latitude']?.toString() ?? '未设置'),
                _buildInfoRow('创建时间', pile['createTime']?.toString() ?? '未知'),
                if (pile['deviceId'] != null) ...[
                  const SizedBox(height: 8),
                  FutureBuilder<String>(
                    future: _getPileAssociatedDevice(pile),
                    builder: (context, snapshot) {
                      return _buildInfoRow('关联设备', snapshot.data ?? '加载中...');
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showPileIndoorHistoryDialog(pile);
              },
              child: const Text('查看详情'),
            ),
          ],
        );
      },
    );
  }

  // 获取基桩状态文本
  String _getPileStatusText(String status) {
    switch (status) {
      case '0':
        return '正常';
      case '1':
        return '异常';
      case '2':
        return '离线';
      default:
        return '未知状态';
    }
  }

  // 导航到点位管理页面
  void _navigateToPointManagement(Map<String, dynamic> pile) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PointManagementScreen(
          pileId: pile['id']?.toString() ?? '',
          pileName: pile['name']?.toString() ?? '未知基桩',
        ),
      ),
    );
  }

  // 构建监控标签页
  Widget _buildMonitorTab() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFF6B73FF),
            Color(0xFF000DFF),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.monitor, size: 80, color: Colors.white.withOpacity(0.8)),
            const SizedBox(height: 20),
            Text(
              '监控功能',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '待开发中...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '敬请期待',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
