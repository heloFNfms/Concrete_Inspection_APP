import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:amap_map/amap_map.dart';
import 'package:x_amap_base/x_amap_base.dart';
import 'dart:math' as math;
import 'package:permission_handler/permission_handler.dart';

/// 基桩地图组件
class PileMapWidget extends StatefulWidget {
  final List<Map<String, dynamic>> piles;
  final Function(Map<String, dynamic>)? onPileTap;
  final CameraPosition? initialCenter;
  final double initialZoom;

  const PileMapWidget({
    super.key,
    required this.piles,
    this.onPileTap,
    this.initialCenter,
    this.initialZoom = 12.0,
  });

  @override
  State<PileMapWidget> createState() => _PileMapWidgetState();
}

class _PileMapWidgetState extends State<PileMapWidget>
    with AutomaticKeepAliveClientMixin {
  // 地图控制器
  AMapController? _mapController;

  // 状态管理
  bool _isMapReady = false;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // 地图标记
  Set<Marker> _markers = {};

  // 默认地图中心点（北京天安门）
  static const CameraPosition _defaultCenter = CameraPosition(
    target: LatLng(39.909187, 116.397451),
    zoom: 12.0,
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    debugPrint('PileMapWidget initState');
    _initializeMap();
  }

  @override
  void didUpdateWidget(PileMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.piles != oldWidget.piles) {
      _updateMarkersIfReady();
    }
  }

  @override
  void dispose() {
    debugPrint('PileMapWidget dispose');
    _mapController = null;
    super.dispose();
  }

  /// 初始化地图
  Future<void> _initializeMap() async {
    try {
      // 请求位置权限
      final hasPermission = await _requestLocationPermission();
      if (!hasPermission) {
        debugPrint('位置权限被拒绝');
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('地图初始化失败: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = '地图初始化失败: $e';
        });
      }
    }
  }

  /// 请求位置权限
  Future<bool> _requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      final granted = status == PermissionStatus.granted;
      if (granted) {
        debugPrint('位置权限已获取');
      }
      return granted;
    } catch (e) {
      debugPrint('请求位置权限失败: $e');
      return false;
    }
  }

  /// 地图创建回调
  void _onMapCreated(AMapController controller) {
    debugPrint('地图创建成功');
    _mapController = controller;

    if (mounted) {
      setState(() {
        _isMapReady = true;
      });

      // 延迟更新标记，确保地图完全准备好
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _isMapReady) {
          _updateMarkers();
        }
      });
    }
  }

  /// 安全地更新标记
  void _updateMarkersIfReady() {
    if (_isMapReady && _mapController != null && mounted) {
      _updateMarkers();
    }
  }

  /// 更新地图标记
  void _updateMarkers() {
    if (!_isMapReady || _mapController == null || !mounted) {
      return;
    }

    try {
      debugPrint('开始更新标记，基桩数量: ${widget.piles.length}');

      final markers = <Marker>{};

      for (int i = 0; i < widget.piles.length; i++) {
        final pile = widget.piles[i];
        final position = _getPositionForPile(pile, i);

        final marker = Marker(
          position: position,
          infoWindow: InfoWindow(
            title: pile['pileName']?.toString() ?? '基桩${i + 1}',
            snippet: '点击查看详情',
          ),
          onTap: (String markerId) {
            debugPrint('标记被点击: ${pile['pileName']}');
            widget.onPileTap?.call(pile);
          },
        );

        markers.add(marker);
      }

      if (mounted) {
        setState(() {
          _markers = markers;
        });

        // 调整地图视野
        if (markers.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted && _isMapReady) {
              _fitMarkersInView();
            }
          });
        }
      }
    } catch (e) {
      debugPrint('更新标记失败: $e');
    }
  }

  /// 获取基桩位置
  LatLng _getPositionForPile(Map<String, dynamic> pile, int index) {
    // 打印详细的基桩数据用于调试
    debugPrint('基桩数据: ${pile.toString()}');
    debugPrint(
      '基桩坐标字段 - latitude: ${pile['latitude']}, longitude: ${pile['longitude']}',
    );

    // 尝试解析实际坐标，支持多种可能的字段名
    final lat =
        _parseCoordinate(pile['latitude']) ??
        _parseCoordinate(pile['lat']) ??
        _parseCoordinate(pile['y']);
    final lng =
        _parseCoordinate(pile['longitude']) ??
        _parseCoordinate(pile['lng']) ??
        _parseCoordinate(pile['lon']) ??
        _parseCoordinate(pile['x']);

    debugPrint('解析后坐标 - lat: $lat, lng: $lng');

    if (lat != null && lng != null && _isValidCoordinate(lat, lng)) {
      debugPrint('使用实际坐标: ($lat, $lng) for ${pile['pileName']}');
      return LatLng(lat, lng);
    }

    // 使用默认位置附近的分布
    final center = widget.initialCenter?.target ?? _defaultCenter.target;
    final radius = 0.005; // 约500米范围，更紧凑的分布
    final angle = (index * 60.0) * (3.14159 / 180.0); // 每个基桩间隔60度
    final lat2 = center.latitude + radius * math.cos(angle);
    final lng2 = center.longitude + radius * math.sin(angle);

    debugPrint(
      '使用模拟坐标: ($lat2, $lng2) for ${pile['pileName']} (index: $index)',
    );
    return LatLng(lat2, lng2);
  }

  /// 解析坐标值
  double? _parseCoordinate(dynamic value) {
    if (value == null) {
      debugPrint('坐标值为null');
      return null;
    }

    try {
      if (value is double) {
        debugPrint('坐标值为double: $value');
        return value;
      }
      if (value is int) {
        debugPrint('坐标值为int: $value');
        return value.toDouble();
      }
      if (value is String) {
        debugPrint('坐标值为string: "$value"');
        if (value.trim().isEmpty) {
          debugPrint('坐标字符串为空');
          return null;
        }
        final parsed = double.tryParse(value.trim());
        debugPrint('解析字符串坐标结果: $parsed');
        return parsed;
      }
      debugPrint('坐标值类型未知: ${value.runtimeType}');
    } catch (e) {
      debugPrint('解析坐标失败: $e');
    }
    return null;
  }

  /// 验证坐标是否有效
  bool _isValidCoordinate(double lat, double lng) {
    return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
  }

  /// 调整地图视野以适应所有标记
  void _fitMarkersInView() {
    if (!_isMapReady ||
        _mapController == null ||
        _markers.isEmpty ||
        !mounted) {
      return;
    }

    try {
      final positions = _markers.map((marker) => marker.position).toList();
      debugPrint('调整地图视野，标记数量: ${positions.length}');

      if (positions.length == 1) {
        // 只有一个标记时，直接移动到该位置
        final target = positions.first;
        _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 15.0),
          ),
          animated: true,
          duration: 800,
        );
      } else {
        // 多个标记时，计算边界并调整缩放
        final bounds = _calculateBounds(positions);
        final zoom = _calculateZoom(bounds);
        final center = LatLng(
          (bounds['north']! + bounds['south']!) / 2,
          (bounds['east']! + bounds['west']!) / 2,
        );

        _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: center, zoom: zoom),
          ),
          animated: true,
          duration: 800,
        );
      }
    } catch (e) {
      debugPrint('调整地图视野失败: $e');
    }
  }

  /// 计算边界
  Map<String, double> _calculateBounds(List<LatLng> positions) {
    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (final pos in positions) {
      minLat = minLat < pos.latitude ? minLat : pos.latitude;
      maxLat = maxLat > pos.latitude ? maxLat : pos.latitude;
      minLng = minLng < pos.longitude ? minLng : pos.longitude;
      maxLng = maxLng > pos.longitude ? maxLng : pos.longitude;
    }

    return {'north': maxLat, 'south': minLat, 'east': maxLng, 'west': minLng};
  }

  /// 计算合适的缩放级别
  double _calculateZoom(Map<String, double> bounds) {
    final latDiff = bounds['north']! - bounds['south']!;
    final lngDiff = bounds['east']! - bounds['west']!;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;

    if (maxDiff > 10) return 5.0;
    if (maxDiff > 5) return 6.0;
    if (maxDiff > 2) return 7.0;
    if (maxDiff > 1) return 8.0;
    if (maxDiff > 0.5) return 9.0;
    if (maxDiff > 0.25) return 10.0;
    if (maxDiff > 0.125) return 11.0;
    if (maxDiff > 0.0625) return 12.0;
    if (maxDiff > 0.03125) return 13.0;
    return 14.0;
  }

  /// 重试加载地图
  void _retryLoadMap() {
    setState(() {
      _hasError = false;
      _isLoading = true;
      _errorMessage = '';
    });
    _initializeMap();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // 必须调用，因为使用了AutomaticKeepAliveClientMixin

    return Container(
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _buildMapContent(),
      ),
    );
  }

  Widget _buildMapContent() {
    if (_hasError) {
      return _buildErrorWidget();
    }

    if (_isLoading) {
      return _buildLoadingWidget();
    }

    return Stack(
      children: [
        AMapWidget(
          onMapCreated: _onMapCreated,
          initialCameraPosition: widget.initialCenter ?? _defaultCenter,
          markers: _markers,
          trafficEnabled: false,
          touchPoiEnabled: true,
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<OneSequenceGestureRecognizer>(
              () => EagerGestureRecognizer(),
            ),
          },
        ),
        if (!_isMapReady)
          Container(
            color: Colors.white.withValues(alpha: 0.8),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: Colors.grey.shade100,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              '正在加载地图...',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage.isNotEmpty ? _errorMessage : '地图加载失败',
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _retryLoadMap, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}
