import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';

class DeviceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> device;

  const DeviceDetailScreen({super.key, required this.device});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _deviceFullData = {};
  List<Map<String, dynamic>> _oilHistoryList = [];
  bool _isLoadingFullData = true;

  // 分页控制器和当前页面索引
  late PageController _pageController;
  int _currentPileIndex = 0;

  // 二级分页控制器（按插入顺序分页）
  Map<int, PageController> _orderPageControllers = {};
  Map<int, int> _currentOrderIndexes = {};

  // 点位数据分页相关
  Map<String, int> _pointCurrentPage = {}; // 每个基桩-插入顺序组合的当前页码
  final int _pointsPerPage = 10; // 每页显示的点位数量

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadDeviceFullData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    // 释放所有二级分页控制器
    for (var controller in _orderPageControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<String?> _getToken() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.token;
  }

  // 获取点位分页数据
  List<Map<String, dynamic>> _getPagedPoints(
    List<Map<String, dynamic>> allPoints,
    int pileIndex,
    int orderNum,
  ) {
    final pageKey = '${pileIndex}_$orderNum';
    final currentPage = _pointCurrentPage[pageKey] ?? 1;
    final startIndex = (currentPage - 1) * _pointsPerPage;
    final endIndex = startIndex + _pointsPerPage;

    if (startIndex >= allPoints.length) {
      return [];
    }

    return allPoints.sublist(
      startIndex,
      endIndex > allPoints.length ? allPoints.length : endIndex,
    );
  }

  // 获取总页数
  int _getTotalPages(List<Map<String, dynamic>> allPoints) {
    return (allPoints.length / _pointsPerPage).ceil();
  }

  // 跳转到指定页
  void _goToPage(int page, int pileIndex, int orderNum) {
    final pageKey = '${pileIndex}_$orderNum';
    setState(() {
      _pointCurrentPage[pageKey] = page;
    });
  }

  Future<void> _loadDeviceFullData() async {
    setState(() {
      _isLoadingFullData = true;
    });

    try {
      final token = await _getToken();
      if (token == null) throw Exception('用户未登录');

      final deviceId = widget.device['deviceId']?.toString();
      if (deviceId == null || deviceId.isEmpty) {
        throw Exception('设备ID无效');
      }

      print('开始加载设备详情数据，设备ID: $deviceId');

      // 并行加载设备完整数据和油量历史数据
      final results = await Future.wait([
        _apiService.getDeviceFullData(token, deviceId).catchError((e) {
          print('设备完整数据请求异常: $e');
          return {'code': 500, 'msg': '设备数据请求失败', 'data': null};
        }),
        _apiService.getDeviceOilHistory(token, deviceId).catchError((e) {
          print('油量历史数据请求异常: $e');
          return {'code': 500, 'msg': '油量历史数据请求失败', 'rows': []};
        }),
      ]);

      final fullDataResponse = results[0];
      final oilHistoryResponse = results[1];

      // 处理设备完整数据
      print(
        '设备完整数据响应: ${fullDataResponse['code']} - ${fullDataResponse['msg']}',
      );

      if (fullDataResponse['code'] == 200) {
        setState(() {
          _deviceFullData = fullDataResponse['data'] ?? {};
        });
        print('设备完整数据加载成功');
      } else {
        print('设备完整数据加载失败: ${fullDataResponse['msg']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('加载设备数据失败: ${fullDataResponse['msg']}')),
          );
        }
      }

      // 处理油量历史数据
      print(
        '油量历史数据响应: ${oilHistoryResponse['code']} - ${oilHistoryResponse['msg']}',
      );

      if (oilHistoryResponse['code'] == 200) {
        setState(() {
          _oilHistoryList = List<Map<String, dynamic>>.from(
            oilHistoryResponse['rows'] ?? [],
          );
        });
        print('油量历史数据加载成功，共${_oilHistoryList.length}条记录');
      } else {
        print('油量历史数据加载失败: ${oilHistoryResponse['msg']}');
      }
    } catch (e) {
      print('加载设备详细数据总体异常: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载设备详细数据失败: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFullData = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device['deviceName']?.toString() ?? '设备详情'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
          ),
        ),
      ),
      body: _isLoadingFullData
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  Container(
                    color: const Color(0xFFFAFAFA),
                    child: const TabBar(
                      labelColor: Color(0xFF2196F3),
                      unselectedLabelColor: Color(0xFF757575),
                      indicatorColor: Color(0xFF2196F3),
                      isScrollable: true,
                      tabs: [
                        Tab(text: '数据概览'),
                        Tab(text: '基桩列表'),
                        Tab(text: '油量历史'),
                        Tab(text: '点位数据'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildOverviewTab(),
                        _buildPileListTab(),
                        _buildOilHistoryTab(),
                        _buildPointDataTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildOverviewTab() {
    final device = _deviceFullData['device'] ?? widget.device;
    final piles = _deviceFullData['piles'] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '设备基本信息',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('设备ID', device['deviceId']?.toString() ?? ''),
                  _buildDetailRow(
                    '设备名称',
                    device['deviceName']?.toString() ?? '',
                  ),
                  _buildDetailRow(
                    '设备编号',
                    device['deviceCode']?.toString() ?? '',
                  ),
                  _buildDetailRow(
                    '所属分组',
                    device['groupName']?.toString() ?? '',
                  ),
                  _buildDetailRow(
                    '油箱油量(%)',
                    device['oilLevel']?.toString() ?? '',
                  ),
                  Row(
                    children: [
                      const Text(
                        '状态: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(device['status']?.toString()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusText(device['status']?.toString()),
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
                  _buildDetailRow('基桩数量', piles.length.toString()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPileListTab() {
    final piles = _deviceFullData['piles'] ?? [];

    if (piles.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无基桩数据', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: piles.length,
      itemBuilder: (context, index) {
        final pile = piles[index];
        final pileInfo = pile['pile'] ?? {};
        final latestIndoor = pile['latestIndoor'] ?? {};
        final points = pile['points'] ?? [];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      '基桩ID: ${pileInfo['pileId'] ?? ''}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        '室内温度',
                        '${latestIndoor['indoorTemp'] ?? '--'}℃',
                        Icons.thermostat,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        '室内湿度',
                        '${latestIndoor['indoorHumidity'] ?? '--'}%',
                        Icons.water_drop,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'CO浓度',
                        '${latestIndoor['coLevel'] ?? '--'}ppm',
                        Icons.air,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        '点位数量',
                        '${points.length}个',
                        Icons.sensors,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOilHistoryTab() {
    if (_oilHistoryList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '暂无油量历史数据',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _oilHistoryList.length,
      itemBuilder: (context, index) {
        final oil = _oilHistoryList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.local_gas_station, color: Colors.orange),
            title: Text('油量: ${oil['oilLevel'] ?? '--'}%'),
            subtitle: Text(
              '记录时间: ${oil['recordTime'] ?? '--'}\n创建时间: ${oil['createTime'] ?? '--'}',
            ),
            trailing: Text(
              '记录ID: ${oil['oilId'] ?? '--'}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPointDataTab() {
    final piles = _deviceFullData['piles'] ?? [];

    if (piles.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sensors_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无基桩数据', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return Column(
      children: [
        // 基桩分页指示器
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: piles.length,
            itemBuilder: (context, index) {
              final pile = piles[index]['pile'] ?? {};
              final isSelected = index == _currentPileIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _currentPileIndex = index;
                  });
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pile['pileName'] ?? '基桩${pile['pileId'] ?? index + 1}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // 分页内容
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPileIndex = index;
              });
            },
            itemCount: piles.length,
            itemBuilder: (context, pileIndex) {
              final pile = piles[pileIndex];
              final pileInfo = pile['pile'] ?? {};
              final points = pile['points'] ?? [];

              if (points.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.sensors_off,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '基桩 "${pileInfo['pileName'] ?? pileInfo['pileId'] ?? ''}" 暂无点位数据',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // 按插入顺序分组点位数据
              Map<int, List<Map<String, dynamic>>> pointsByOrder = {};
              for (var pointData in points) {
                final point = pointData['point'] ?? {};
                final orderNum = point['orderNum'] ?? 0;
                if (!pointsByOrder.containsKey(orderNum)) {
                  pointsByOrder[orderNum] = [];
                }
                pointsByOrder[orderNum]!.add(pointData);
              }

              // 获取排序后的插入顺序列表
              List<int> sortedOrders = pointsByOrder.keys.toList()..sort();

              if (sortedOrders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.sensors_off,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '基桩 "${pileInfo['pileName'] ?? pileInfo['pileId'] ?? ''}" 暂无点位数据',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // 确保当前基桩有对应的二级分页控制器
              if (!_orderPageControllers.containsKey(pileIndex)) {
                _orderPageControllers[pileIndex] = PageController();
                _currentOrderIndexes[pileIndex] = 0;
              }

              return Column(
                children: [
                  // 插入顺序分页指示器
                  if (sortedOrders.length > 1)
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 16,
                      ),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: sortedOrders.length,
                        itemBuilder: (context, orderIndex) {
                          final orderNum = sortedOrders[orderIndex];
                          final isSelected =
                              orderIndex ==
                              (_currentOrderIndexes[pileIndex] ?? 0);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _currentOrderIndexes[pileIndex] = orderIndex;
                              });
                              _orderPageControllers[pileIndex]?.animateToPage(
                                orderIndex,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.orange
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                '点位 $orderNum',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  // 按插入顺序分页的点位内容
                  Expanded(
                    child: PageView.builder(
                      controller: _orderPageControllers[pileIndex],
                      onPageChanged: (orderIndex) {
                        setState(() {
                          _currentOrderIndexes[pileIndex] = orderIndex;
                        });
                      },
                      itemCount: sortedOrders.length,
                      itemBuilder: (context, orderIndex) {
                        final orderNum = sortedOrders[orderIndex];
                        final orderPoints = pointsByOrder[orderNum] ?? [];

                        final pageKey = '${pileIndex}_$orderNum';
                        final currentPage = _pointCurrentPage[pageKey] ?? 1;
                        final totalPages = _getTotalPages(orderPoints);
                        final pagedPoints = _getPagedPoints(
                          orderPoints,
                          pileIndex,
                          orderNum,
                        );

                        return Column(
                          children: [
                            // 分页信息
                            if (totalPages > 1)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '共 ${orderPoints.length} 个点位，第 $currentPage/$totalPages 页',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const Spacer(),
                                    // 分页控制按钮
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: currentPage > 1
                                              ? () => _goToPage(
                                                  currentPage - 1,
                                                  pileIndex,
                                                  orderNum,
                                                )
                                              : null,
                                          icon: const Icon(Icons.chevron_left),
                                          iconSize: 20,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey[300]!,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            '$currentPage',
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: currentPage < totalPages
                                              ? () => _goToPage(
                                                  currentPage + 1,
                                                  pileIndex,
                                                  orderNum,
                                                )
                                              : null,
                                          icon: const Icon(Icons.chevron_right),
                                          iconSize: 20,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            // 点位列表
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: pagedPoints.length,
                                itemBuilder: (context, pointIndex) {
                                  final pointData = pagedPoints[pointIndex];
                                  final point = pointData['point'] ?? {};
                                  final latestData =
                                      pointData['latestData'] ?? {};

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.sensors,
                                                color: Colors.green,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '点位: ${point['pointName'] ?? point['pointCode'] ?? ''}',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const Spacer(),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: point['status'] == '0'
                                                      ? Colors.green
                                                      : Colors.red,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  point['status'] == '0'
                                                      ? '正常'
                                                      : '异常',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '所属基桩: ${pileInfo['pileName'] ?? pileInfo['pileId'] ?? '--'}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '插入顺序: ${point['orderNum'] ?? '--'}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '编号: ${point['pointCode'] ?? '--'}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: _buildInfoItem(
                                                  '混凝土温度',
                                                  '${point['concreteTemp'] ?? '--'}℃',
                                                  Icons.thermostat,
                                                ),
                                              ),
                                              Expanded(
                                                child: _buildInfoItem(
                                                  '电量',
                                                  _getBatteryLevelText(
                                                    point['batteryLevel'],
                                                  ),
                                                  Icons.battery_std,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (latestData.isNotEmpty) ...[
                                            const SizedBox(height: 12),
                                            const Text(
                                              '最新传感器数据:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: _buildInfoItem(
                                                    '温度',
                                                    '${latestData['temperature'] ?? '--'}℃',
                                                    Icons.device_thermostat,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: _buildInfoItem(
                                                    '湿度',
                                                    '${latestData['humidity'] ?? '--'}%',
                                                    Icons.water_damage,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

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

  // 将电量百分比转换为1-6格显示
  String _getBatteryLevelText(dynamic batteryLevel) {
    if (batteryLevel == null) return '--';

    double? level;
    if (batteryLevel is double) {
      level = batteryLevel;
    } else if (batteryLevel is int) {
      level = batteryLevel.toDouble();
    } else {
      level = double.tryParse(batteryLevel.toString());
    }

    if (level == null) return '--';

    // 将0-100%的电量映射到1-6格
    int gridLevel;
    if (level <= 0) {
      gridLevel = 1;
    } else if (level <= 16.67) {
      gridLevel = 1;
    } else if (level <= 33.33) {
      gridLevel = 2;
    } else if (level <= 50) {
      gridLevel = 3;
    } else if (level <= 66.67) {
      gridLevel = 4;
    } else if (level <= 83.33) {
      gridLevel = 5;
    } else {
      gridLevel = 6;
    }

    return '${gridLevel}格';
  }
}
