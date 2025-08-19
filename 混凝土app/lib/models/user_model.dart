class User {
  final String userId;
  final String userName;
  final String nickName;
  final String? avatar;
  final List<String> roles;
  final List<String> permissions;

  User({
    required this.userId,
    required this.userName,
    required this.nickName,
    this.avatar,
    required this.roles,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId']?.toString() ?? '',
      userName: json['userName'] ?? '',
      nickName: json['nickName'] ?? '',
      avatar: json['avatar'],
      roles: _parseStringList(json['roles']),
      permissions: _parseStringList(json['permissions']),
    );
  }

  static List<String> _parseStringList(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data.map((item) => item.toString()).toList();
    }
    if (data is Map) {
      // 如果是Map对象，尝试提取有用信息或返回空列表
      return [];
    }
    return [data.toString()];
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'nickName': nickName,
      'avatar': avatar,
      'roles': roles,
      'permissions': permissions,
    };
  }
}

class LoginResponse {
  final String token;
  final User? user;

  LoginResponse({required this.token, this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

class CaptchaResponse {
  final bool captchaEnabled;
  final String? img;
  final String? uuid;

  CaptchaResponse({required this.captchaEnabled, this.img, this.uuid});

  factory CaptchaResponse.fromJson(Map<String, dynamic> json) {
    return CaptchaResponse(
      captchaEnabled: json['captchaEnabled'] ?? true,
      img: json['img'],
      uuid: json['uuid'],
    );
  }
}
