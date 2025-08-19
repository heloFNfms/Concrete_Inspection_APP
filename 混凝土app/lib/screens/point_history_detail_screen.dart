import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/point_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/loading_widget.dart';

class PointHistoryDetailScreen extends StatefulWidget {
  final String pointId;
  final String pointName;
  final String? pileId;
  final String? pileName;

  const PointHistoryDetailScreen({
    Key? key,
    required this.pointId,
    required this.pointName,
    this.pileId,
    this.pileName,
  }) : super(key: key);

  @override
  State<PointHistoryDetailScreen> createState() =>
      _PointHistoryDetailScreenState();
}

class _PointHistoryDetailScreenState extends State<PointHistoryDetailScreen> {
  final ApiService _apiService = ApiService();
  final ScrollController _scrollController = ScrollController();

  List<PointSensorData> _historyData = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  int _currentPage = 1;
  int _pageSize = 20;
  int _totalCount = 0;
  bool _hasMore = true;

  DateTime? _startDate;
  DateTime? _endDate;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _loadHistoryData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (_hasMore && !_isLoading) {
        _loadMoreData();
      }
    }
  }

  Future<void> _loadHistoryData({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _isRefreshing = true;
        _currentPage = 1;
        _hasMore = true;
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        throw Exception('用户未登录');
      }

      Map<String, dynamic> params = {
        'pageNum': _currentPage,
        'pageSize': _pageSize,
      };

      // 添加日期范围过滤
      if (_selectedDateRange != null) {
        params['beginTime'] = _formatDate(_selectedDateRange!.start);
        params['endTime'] = _formatDate(_selectedDateRange!.end);
      }

      final response = await _apiService.getPointHistoryData(
        token,
        pointId: widget.pointId,
        params: params,
      );

      if (response['code'] == 200) {
        final List<dynamic> data = response['rows'] ?? [];
        final List<PointSensorData> newData = data
            .map((item) => PointSensorData.fromJson(item))
            .toList();

        setState(() {
          if (refresh || _currentPage == 1) {
            _historyData = newData;
          } else {
            _historyData.addAll(newData);
          }
          _totalCount = response['total'] ?? 0;
          _hasMore = newData.length >= _pageSize;
        });
      } else {
        throw Exception(response['msg'] ?? '获取历史数据失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('获取历史数据失败: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _loadMoreData() async {
    _currentPage++;
    await _loadHistoryData();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      locale: const Locale('zh', 'CN'),
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
      _currentPage = 1;
      _loadHistoryData(refresh: true);
    }
  }

  void _clearDateRange() {
    setState(() {
      _selectedDateRange = null;
    });
    _currentPage = 1;
    _loadHistoryData(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.pointName} - 历史数据'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadHistoryData(refresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          // 点位信息卡片
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Text(
                      '点位信息',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: Text('点位编号: ${widget.pointId}')),
                    if (widget.pileId != null)
                      Expanded(child: Text('所属基桩: ${widget.pileId}')),
                  ],
                ),
              ],
            ),
          ),
          // 时间范围筛选
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectDateRange,
                        icon: const Icon(Icons.date_range),
                        label: Text(
                          _selectedDateRange != null
                              ? '${_formatDate(_selectedDateRange!.start)} 至 ${_formatDate(_selectedDateRange!.end)}'
                              : '选择时间范围',
                        ),
                      ),
                    ),
                    if (_selectedDateRange != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _clearDateRange,
                        icon: const Icon(Icons.clear),
                        tooltip: '清除时间范围',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Spacer(),
                    Text(
                      '共 $_totalCount 条记录',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 历史数据列表
          Expanded(
            child: _isRefreshing
                ? const LoadingWidget(message: '正在刷新...')
                : _historyData.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.timeline_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '暂无历史数据',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _historyData.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= _historyData.length) {
                        return _isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : const SizedBox.shrink();
                      }

                      final data = _historyData[index];
                      return _buildHistoryCard(data);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(PointSensorData data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '采集时间',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                Text(
                  data.collectTime ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDataItem(
                    '混凝土温度',
                    data.temperature != null
                        ? '${data.temperature!.toStringAsFixed(1)}℃'
                        : 'N/A',
                    Icons.thermostat,
                    _getTemperatureColor(data.temperature),
                  ),
                ),
                Expanded(
                  child: _buildDataItem(
                    '湿度',
                    data.humidity != null
                        ? '${data.humidity!.toStringAsFixed(1)}%'
                        : 'N/A',
                    Icons.water_drop,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildDataItem(
                    '传感器电量',
                    _getBatteryLevelText(data.batteryLevel),
                    Icons.battery_std,
                    _getBatteryColor(data.batteryLevel),
                  ),
                ),
                const Expanded(child: SizedBox()), // 占位
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getTemperatureColor(double? temperature) {
    if (temperature == null) return Colors.grey;
    if (temperature < 0) return Colors.blue;
    if (temperature < 20) return Colors.green;
    if (temperature < 35) return Colors.orange;
    return Colors.red;
  }

  Color _getBatteryColor(double? batteryLevel) {
    if (batteryLevel == null) return Colors.grey;
    if (batteryLevel < 20) return Colors.red;
    if (batteryLevel < 50) return Colors.orange;
    return Colors.green;
  }

  // 将电量百分比转换为1-6格显示
  String _getBatteryLevelText(double? batteryLevel) {
    if (batteryLevel == null) return '--';

    // 将0-100%的电量映射到1-6格
    int level;
    if (batteryLevel <= 0) {
      level = 1;
    } else if (batteryLevel <= 16.67) {
      level = 1;
    } else if (batteryLevel <= 33.33) {
      level = 2;
    } else if (batteryLevel <= 50) {
      level = 3;
    } else if (batteryLevel <= 66.67) {
      level = 4;
    } else if (batteryLevel <= 83.33) {
      level = 5;
    } else {
      level = 6;
    }

    return '${level}格';
  }
}
