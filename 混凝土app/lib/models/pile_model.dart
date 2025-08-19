class PileModel {
  final String? id;
  final String? name;
  final String? description;
  final String? location;
  final String? longitude;
  final String? latitude;
  final String? status;
  final String? deviceId;
  final String? createTime;
  final String? updateTime;
  final String? remark;

  PileModel({
    this.id,
    this.name,
    this.description,
    this.location,
    this.longitude,
    this.latitude,
    this.status,
    this.deviceId,
    this.createTime,
    this.updateTime,
    this.remark,
  });

  factory PileModel.fromJson(Map<String, dynamic> json) {
    return PileModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      description: json['description']?.toString(),
      location: json['location']?.toString(),
      longitude: json['longitude']?.toString(),
      latitude: json['latitude']?.toString(),
      status: json['status']?.toString(),
      deviceId: json['deviceId']?.toString(),
      createTime: json['createTime']?.toString(),
      updateTime: json['updateTime']?.toString(),
      remark: json['remark']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'longitude': longitude,
      'latitude': latitude,
      'status': status,
      'deviceId': deviceId,
      'createTime': createTime,
      'updateTime': updateTime,
      'remark': remark,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'longitude': longitude,
      'latitude': latitude,
      'deviceId': deviceId,
      'remark': remark,
    };
  }

  PileModel copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    String? longitude,
    String? latitude,
    String? status,
    String? deviceId,
    String? createTime,
    String? updateTime,
    String? remark,
  }) {
    return PileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      longitude: longitude ?? this.longitude,
      latitude: latitude ?? this.latitude,
      status: status ?? this.status,
      deviceId: deviceId ?? this.deviceId,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
      remark: remark ?? this.remark,
    );
  }

  // 获取状态文本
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
        return 'green';
      case '1':
        return 'orange';
      case '2':
        return 'red';
      default:
        return 'grey';
    }
  }
}
