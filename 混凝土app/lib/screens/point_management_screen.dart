import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/point_model.dart';
import '../models/pile_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/loading_widget.dart';

class PointManagementScreen extends StatefulWidget {
  final String? pileId;
  final String? pileName;

  const PointManagementScreen({Key? key, this.pileId, this.pileName})
    : super(key: key);

  @override
  State<PointManagementScreen> createState() => _PointManagementScreenState();
}

class _PointManagementScreenState extends State<PointManagementScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<PointModel> _points = [];
  List<PointModel> _filteredPoints = [];
  bool _isLoading = true;
  String _searchKeyword = '';
  String _selectedStatus = '全部';
  final List<String> _statusOptions = ['全部', '正常', '异常', '离线'];

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPoints() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        _showErrorSnackBar('用户未登录');
        return;
      }

      final response = await _apiService.getPointList(
        token,
        params: widget.pileId != null ? {'pileId': widget.pileId} : {},
      );

      if (response['code'] == 200) {
        final List<dynamic> data = response['rows'] ?? [];
        _points = data.map((json) => PointModel.fromJson(json)).toList();
        _filterPoints();
      } else {
        _showErrorSnackBar('加载点位数据失败: ${response['msg']}');
      }
    } catch (e) {
      _showErrorSnackBar('加载点位数据失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterPoints() {
    setState(() {
      _filteredPoints = _points.where((point) {
        final matchesKeyword =
            _searchKeyword.isEmpty ||
            point.pointName?.toLowerCase().contains(
                  _searchKeyword.toLowerCase(),
                ) ==
                true ||
            point.pointId?.toLowerCase().contains(
                  _searchKeyword.toLowerCase(),
                ) ==
                true;

        final matchesStatus =
            _selectedStatus == '全部' || point.statusText == _selectedStatus;

        return matchesKeyword && matchesStatus;
      }).toList();
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchKeyword = value;
    });
    _filterPoints();
  }

  void _onStatusChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedStatus = value;
      });
      _filterPoints();
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Future<void> _deletePoint(PointModel point) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除点位 "${point.pointName ?? point.pointId}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && point.pointId != null) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final token = authProvider.token;

        if (token == null) {
          _showErrorSnackBar('用户未登录');
          return;
        }

        final response = await _apiService.deletePoint(token, point.pointId!);
        if (response['code'] == 200) {
          _showSuccessSnackBar('删除成功');
          _loadPoints();
        } else {
          _showErrorSnackBar('删除失败: ${response['msg']}');
        }
      } catch (e) {
        _showErrorSnackBar('删除失败: $e');
      }
    }
  }

  void _showAddPointDialog() {
    _showPointDialog(null);
  }

  void _showEditPointDialog(PointModel point) {
    _showPointDialog(point);
  }

  void _showPointDialog(PointModel? point) {
    final isEdit = point != null;
    final nameController = TextEditingController(text: point?.pointName ?? '');
    final orderController = TextEditingController(
      text: point?.orderNum?.toString() ?? '',
    );
    final remarkController = TextEditingController(text: point?.remark ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? '修改点位' : '新增点位'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '点位名称',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: orderController,
                decoration: const InputDecoration(
                  labelText: '插入顺序',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: remarkController,
                decoration: const InputDecoration(
                  labelText: '备注',
                  border: OutlineInputBorder(),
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
          ElevatedButton(
            onPressed: () => _savePoint(
              point,
              nameController.text,
              orderController.text,
              remarkController.text,
            ),
            child: Text(isEdit ? '保存' : '添加'),
          ),
        ],
      ),
    );
  }

  Future<void> _savePoint(
    PointModel? point,
    String name,
    String order,
    String remark,
  ) async {
    if (name.trim().isEmpty) {
      _showErrorSnackBar('请输入点位名称');
      return;
    }

    final orderNum = int.tryParse(order);
    if (orderNum == null) {
      _showErrorSnackBar('请输入有效的插入顺序');
      return;
    }

    Navigator.of(context).pop();

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        _showErrorSnackBar('用户未登录');
        return;
      }

      Map<String, dynamic> response;
      if (point != null) {
        // 修改点位
        response = await _apiService.updatePoint(token, {
          'pointId': point.pointId,
          'pointName': name.trim(),
          'orderNum': orderNum,
          'remark': remark.trim(),
          'pileId': widget.pileId,
        });
      } else {
        // 新增点位
        response = await _apiService.addPoint(token, {
          'pointName': name.trim(),
          'orderNum': orderNum,
          'remark': remark.trim(),
          'pileId': widget.pileId,
        });
      }

      if (response['code'] == 200) {
        _showSuccessSnackBar(point != null ? '修改成功' : '添加成功');
        _loadPoints();
      } else {
        _showErrorSnackBar(
          '${point != null ? '修改' : '添加'}失败: ${response['msg']}',
        );
      }
    } catch (e) {
      _showErrorSnackBar('${point != null ? '修改' : '添加'}失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.pileName != null ? '${widget.pileName} - 点位管理' : '点位管理',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadPoints,
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
          ),
        ],
      ),
      body: Column(
        children: [
          // 基桩信息卡片
          if (widget.pileId != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '基桩: ${widget.pileName ?? widget.pileId}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 搜索和筛选区域
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: '搜索点位名称或ID',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _selectedStatus,
                      items: _statusOptions.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: _onStatusChanged,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddPointDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('新增点位'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '共 ${_filteredPoints.length} 个点位',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 点位列表
          Expanded(
            child: _isLoading
                ? const LoadingWidget(message: '加载中...')
                : _filteredPoints.isEmpty
                ? const Center(
                    child: Text(
                      '暂无点位数据',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredPoints.length,
                    itemBuilder: (context, index) {
                      final point = _filteredPoints[index];
                      return _buildPointCard(point);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointCard(PointModel point) {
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.pointName ?? point.pointId ?? '未知点位',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (point.pointId != null)
                        Text(
                          'ID: ${point.pointId}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(point.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    point.statusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    '插入顺序',
                    point.orderNum?.toString() ?? '未设置',
                    Icons.sort,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    '混凝土温度',
                    '${point.concreteTemp ?? '--'}°C',
                    Icons.thermostat,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    '电池电量',
                    _getBatteryLevelText(point.batteryLevel),
                    Icons.battery_std,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    '创建时间',
                    point.createTime ?? '未知',
                    Icons.access_time,
                  ),
                ),
              ],
            ),
            if (point.remark != null && point.remark!.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '备注: ${point.remark}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditPointDialog(point),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('修改'),
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deletePoint(point),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('删除'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case '0':
        return Colors.green;
      case '1':
        return Colors.red;
      case '2':
        return Colors.orange;
      default:
        return Colors.grey;
    }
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
