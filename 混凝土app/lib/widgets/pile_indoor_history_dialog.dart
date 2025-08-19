import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class PileIndoorHistoryDialog extends StatefulWidget {
  final Map<String, dynamic> pile;
  final ApiService apiService;

  const PileIndoorHistoryDialog({
    super.key,
    required this.pile,
    required this.apiService,
  });

  @override
  State<PileIndoorHistoryDialog> createState() =>
      _PileIndoorHistoryDialogState();
}

class _PileIndoorHistoryDialogState extends State<PileIndoorHistoryDialog> {
  List<Map<String, dynamic>> historyData = [];
  Map<String, dynamic>? pileDetailData;
  bool isLoading = true;
  bool isLoadingDetail = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPileData();
  }

  Future<void> _loadPileData() async {
    await Future.wait([_loadPileDetail(), _loadHistoryData()]);
  }

  Future<void> _loadPileDetail() async {
    try {
      setState(() {
        isLoadingDetail = true;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        setState(() {
          isLoadingDetail = false;
        });
        return;
      }

      final pileId =
          widget.pile['pileId']?.toString() ?? widget.pile['id']?.toString();
      if (pileId == null || pileId.isEmpty) {
        setState(() {
          isLoadingDetail = false;
        });
        return;
      }

      final response = await widget.apiService.getPileDetail(token, pileId);

      if (response['code'] == 200) {
        setState(() {
          pileDetailData = response['data'];
          isLoadingDetail = false;
        });
      } else {
        setState(() {
          isLoadingDetail = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoadingDetail = false;
      });
      if (kDebugMode) {
        print('获取基桩详情失败: $e');
      }
    }
  }

  Future<void> _loadHistoryData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        setState(() {
          errorMessage = '请先登录';
          isLoading = false;
        });
        return;
      }

      final pileId =
          widget.pile['pileId']?.toString() ?? widget.pile['id']?.toString();
      if (pileId == null || pileId.isEmpty) {
        setState(() {
          errorMessage = '基桩ID无效';
          isLoading = false;
        });
        return;
      }

      final response = await widget.apiService.getPileIndoorHistory(
        token,
        pileId,
      );

      if (response['code'] == 200) {
        final List<dynamic> rows = response['rows'] ?? [];
        setState(() {
          historyData = rows
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['msg'] ?? '获取历史数据失败';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = '获取历史数据失败: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题栏
            Row(
              children: [
                const Icon(Icons.history, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '基桩室内环境历史数据',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),

            // 基桩信息
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '基桩名称: ${_getPileDisplayName()}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${_getPileId()}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _loadPileData,
                        icon: const Icon(Icons.refresh),
                        tooltip: '刷新数据',
                      ),
                    ],
                  ),
                  if (pileDetailData != null) ...[
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildPileDetailInfo(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 数据列表
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在加载历史数据...'),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadHistoryData,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    if (historyData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无历史数据', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: historyData.length,
      itemBuilder: (context, index) {
        final item = historyData[index];
        return _buildHistoryItem(item);
      },
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(item['recordTime'] ?? item['createTime']),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  'ID: ${item['indoorId'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildDataItem(
                    '室内温度',
                    '${item['indoorTemp'] ?? 0}°C',
                    Icons.thermostat,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildDataItem(
                    '室内湿度',
                    '${item['indoorHumidity'] ?? 0}%',
                    Icons.water_drop,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildDataItem(
                    'CO浓度',
                    '${item['coLevel'] ?? 0}ppm',
                    Icons.air,
                    Colors.red,
                  ),
                ),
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
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(dynamic dateTime) {
    if (dateTime == null) return 'N/A';

    try {
      DateTime dt;
      if (dateTime is String) {
        dt = DateTime.parse(dateTime);
      } else {
        dt = dateTime as DateTime;
      }

      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime.toString();
    }
  }

  String _getPileDisplayName() {
    if (pileDetailData != null) {
      return pileDetailData!['remark'] ??
          pileDetailData!['pileName'] ??
          pileDetailData!['name'] ??
          '未命名';
    }
    return widget.pile['name'] ??
        widget.pile['pileName'] ??
        widget.pile['remark'] ??
        '未命名';
  }

  String _getPileId() {
    if (pileDetailData != null) {
      return pileDetailData!['pileId']?.toString() ??
          pileDetailData!['id']?.toString() ??
          'N/A';
    }
    return widget.pile['pileId']?.toString() ??
        widget.pile['id']?.toString() ??
        'N/A';
  }

  Widget _buildPileDetailInfo() {
    if (pileDetailData == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '基桩详细信息',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 8),
        _buildInfoRow('基桩编码', pileDetailData!['pileCode']),
        _buildInfoRow('位置信息', pileDetailData!['location']),
        _buildInfoRow('经度', pileDetailData!['longitude']?.toString()),
        _buildInfoRow('纬度', pileDetailData!['latitude']?.toString()),
        _buildInfoRow(
          '状态',
          _getPileStatusText(pileDetailData!['status']?.toString()),
        ),
        _buildInfoRow('创建时间', pileDetailData!['createTime']),
        _buildInfoRow('更新时间', pileDetailData!['updateTime']),
        if (pileDetailData!['deviceId'] != null)
          _buildInfoRow('关联设备ID', pileDetailData!['deviceId']?.toString()),
      ],
    );
  }

  Widget _buildInfoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? '未设置',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _getPileStatusText(String? status) {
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
}
