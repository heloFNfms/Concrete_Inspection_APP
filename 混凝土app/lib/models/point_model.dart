class PointModel {
  final String? pointId;
  final String? pileId;
  final String? pointName;
  final int? orderNum;
  final double? concreteTemp;
  final double? batteryLevel;
  final String? status;
  final String? remark;
  final String? createTime;
  final String? updateTime;

  PointModel({
    this.pointId,
    this.pileId,
    this.pointName,
    this.orderNum,
    this.concreteTemp,
    this.batteryLevel,
    this.status,
    this.remark,
    this.createTime,
    this.updateTime,
  });

  factory PointModel.fromJson(Map<String, dynamic> json) {
    return PointModel(
      pointId: json['pointId']?.toString(),
      pileId: json['pileId']?.toString(),
      pointName: json['pointName']?.toString(),
      orderNum: json['orderNum'] is int
          ? json['orderNum']
          : int.tryParse(json['orderNum']?.toString() ?? ''),
      concreteTemp: json['concreteTemp'] is double
          ? json['concreteTemp']
          : double.tryParse(json['concreteTemp']?.toString() ?? ''),
      batteryLevel: json['batteryLevel'] is double
          ? json['batteryLevel']
          : double.tryParse(json['batteryLevel']?.toString() ?? ''),
      status: json['status']?.toString(),
      remark: json['remark']?.toString(),
      createTime: json['createTime']?.toString(),
      updateTime: json['updateTime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pointId': pointId,
      'pileId': pileId,
      'pointName': pointName,
      'orderNum': orderNum,
      'concreteTemp': concreteTemp,
      'batteryLevel': batteryLevel,
      'status': status,
      'remark': remark,
      'createTime': createTime,
      'updateTime': updateTime,
    };
  }

  // 创建用于新增/修改的数据（排除自动生成的字段）
  Map<String, dynamic> toCreateJson() {
    return {
      if (pointId != null) 'pointId': pointId,
      if (pileId != null) 'pileId': pileId,
      if (pointName != null) 'pointName': pointName,
      if (orderNum != null) 'orderNum': orderNum,
      if (concreteTemp != null) 'concreteTemp': concreteTemp,
      if (batteryLevel != null) 'batteryLevel': batteryLevel,
      if (status != null) 'status': status,
      if (remark != null) 'remark': remark,
    };
  }

  PointModel copyWith({
    String? pointId,
    String? pileId,
    String? pointName,
    int? orderNum,
    double? concreteTemp,
    double? batteryLevel,
    String? status,
    String? remark,
    String? createTime,
    String? updateTime,
  }) {
    return PointModel(
      pointId: pointId ?? this.pointId,
      pileId: pileId ?? this.pileId,
      pointName: pointName ?? this.pointName,
      orderNum: orderNum ?? this.orderNum,
      concreteTemp: concreteTemp ?? this.concreteTemp,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      status: status ?? this.status,
      remark: remark ?? this.remark,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  // 获取状态显示文本
  String get statusText {
    switch (status) {
      case '0':
        return '正常';
      case '1':
        return '异常';
      case '2':
        return '离线';
      default:
        return '未知';
    }
  }

  // 获取状态颜色
  String get statusColor {
    switch (status) {
      case '0':
        return '#67C23A'; // 绿色
      case '1':
        return '#F56C6C'; // 红色
      case '2':
        return '#E6A23C'; // 橙色
      default:
        return '#909399'; // 灰色
    }
  }

  @override
  String toString() {
    return 'PointModel{pointId: $pointId, pileId: $pileId, pointName: $pointName, orderNum: $orderNum, concreteTemp: $concreteTemp, batteryLevel: $batteryLevel, status: $status, remark: $remark, createTime: $createTime, updateTime: $updateTime}';
  }
}

// 点位传感器数据模型
class PointSensorData {
  final String? collectTime;
  final double? temperature;
  final double? humidity;
  final double? batteryLevel;
  final String? pointId;

  PointSensorData({
    this.collectTime,
    this.temperature,
    this.humidity,
    this.batteryLevel,
    this.pointId,
  });

  factory PointSensorData.fromJson(Map<String, dynamic> json) {
    return PointSensorData(
      collectTime: json['collectTime']?.toString(),
      temperature: json['temperature'] is double
          ? json['temperature']
          : double.tryParse(json['temperature']?.toString() ?? ''),
      humidity: json['humidity'] is double
          ? json['humidity']
          : double.tryParse(json['humidity']?.toString() ?? ''),
      batteryLevel: json['batteryLevel'] is double
          ? json['batteryLevel']
          : double.tryParse(json['batteryLevel']?.toString() ?? ''),
      pointId: json['pointId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'collectTime': collectTime,
      'temperature': temperature,
      'humidity': humidity,
      'batteryLevel': batteryLevel,
      'pointId': pointId,
    };
  }

  @override
  String toString() {
    return 'PointSensorData{collectTime: $collectTime, temperature: $temperature, humidity: $humidity, batteryLevel: $batteryLevel, pointId: $pointId}';
  }
}
