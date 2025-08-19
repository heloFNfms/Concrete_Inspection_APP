import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  // API基础URL - 与网页端保持一致
  static const String baseUrl = 'http://150.158.94.93:9095';
  
  // 请求超时时间
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 15);

  // HTTP客户端
  final http.Client _client = http.Client();

  // 通用请求头
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // 带Token的请求头
  Map<String, String> _headersWithToken(String token) => {
    ..._headers,
    'Authorization': 'Bearer $token',
  };

  // 登录
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    String? code,
    String? uuid,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/login'),
        headers: {..._headers, 'isToken': 'false', 'repeatSubmit': 'false'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'code': code ?? '',
          'uuid': uuid ?? '',
        }),
      ).timeout(requestTimeout);

      if (kDebugMode) {
        print('登录请求: ${response.statusCode}');
        print('登录响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('登录错误: $e');
      }
      if (e.toString().contains('TimeoutException')) {
        throw Exception('请求超时，请检查网络连接或后端服务状态');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('网络连接失败，请检查网络设置和后端服务地址');
      } else {
        throw Exception('登录失败: ${e.toString()}');
      }
    }
  }

  // 获取验证码
  Future<Map<String, dynamic>> getCaptcha() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/captchaImage'),
        headers: _headers,
      ).timeout(requestTimeout);

      if (kDebugMode) {
        print('验证码请求: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'captchaEnabled': data['captchaEnabled'] ?? true,
          'img': data['img'] ?? '',
          'uuid': data['uuid'] ?? '',
          'code': data['code'] ?? 200,
        };
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取验证码错误: $e');
      }
      if (e.toString().contains('TimeoutException')) {
        throw Exception('验证码请求超时，请检查网络连接');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('网络连接失败，无法获取验证码');
      } else {
        // 验证码获取失败时返回默认值，但记录错误
        print('验证码获取失败，使用默认配置: $e');
        return {'captchaEnabled': false, 'img': '', 'uuid': '', 'code': 500};
      }
    }
  }

  // ==================== 报警管理相关接口 ====================

  // 获取报警列表
  Future<Map<String, dynamic>> getAlarmList(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/alarm/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where(
              (entry) =>
                  entry.value != null && entry.value.toString().isNotEmpty,
            )
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取报警列表请求: $url');
        print('获取报警列表响应: ${response.statusCode}');
        print('获取报警列表响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取报警列表错误: $e');
      }
      rethrow;
    }
  }

  // 获取单个报警详情
  Future<Map<String, dynamic>> getAlarm(String token, String alarmId) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/alarm/$alarmId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取报警详情请求: /device/alarm/$alarmId');
        print('获取报警详情响应: ${response.statusCode}');
        print('获取报警详情响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取报警详情错误: $e');
      }
      rethrow;
    }
  }

  // 确认报警
  Future<Map<String, dynamic>> confirmAlarm(
    String token,
    String alarmId,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/alarm/confirm/$alarmId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('确认报警请求: /device/alarm/confirm/$alarmId');
        print('确认报警响应: ${response.statusCode}');
        print('确认报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('解决报警错误: $e');
      }
      rethrow;
    }
  }

  // 应答报警
  Future<Map<String, dynamic>> acknowledgeAlarm(
    String token,
    String alarmId,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/alarm/$alarmId/acknowledge'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('应答报警请求: /device/alarm/$alarmId/acknowledge');
        print('应答报警响应: ${response.statusCode}');
        print('应答报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('应答报警错误: $e');
      }
      rethrow;
    }
  }

  // 解决报警
  Future<Map<String, dynamic>> resolveAlarm(
    String token,
    String alarmId, {
    String? remark,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (remark != null && remark.isNotEmpty) {
        body['remark'] = remark;
      }

      final response = await _client.put(
        Uri.parse('$baseUrl/device/alarm/$alarmId/resolve'),
        headers: _headersWithToken(token),
        body: body.isNotEmpty ? jsonEncode(body) : null,
      );

      if (kDebugMode) {
        print('解决报警请求: /device/alarm/$alarmId/resolve');
        print('解决报警请求体: ${body.isNotEmpty ? jsonEncode(body) : "无"}');
        print('解决报警响应: ${response.statusCode}');
        print('解决报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('解决报警错误: $e');
      }
      rethrow;
    }
  }

  // 删除报警
  Future<Map<String, dynamic>> deleteAlarm(String token, String alarmId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/alarm/$alarmId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除报警请求: /device/alarm/$alarmId');
        print('删除报警响应: ${response.statusCode}');
        print('删除报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除报警错误: $e');
      }
      rethrow;
    }
  }

  // 批量删除报警
  Future<Map<String, dynamic>> batchDeleteAlarms(
    String token,
    List<String> alarmIds,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/alarm/${alarmIds.join(',')}'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('批量删除报警请求: /device/alarm/${alarmIds.join(',')}');
        print('批量删除报警响应: ${response.statusCode}');
        print('批量删除报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('批量删除报警错误: $e');
      }
      rethrow;
    }
  }

  // 获取未确认报警列表
  Future<Map<String, dynamic>> getUnconfirmedAlarms(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/alarm/unconfirmed';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where(
              (entry) =>
                  entry.value != null && entry.value.toString().isNotEmpty,
            )
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取未确认报警请求: $url');
        print('获取未确认报警响应: ${response.statusCode}');
        print('获取未确认报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取未确认报警错误: $e');
      }
      rethrow;
    }
  }

  // 根据设备ID获取报警列表
  Future<Map<String, dynamic>> getAlarmsByDeviceId(
    String token,
    String deviceId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/alarm/listByDeviceId/$deviceId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('根据设备ID获取报警请求: /device/alarm/listByDeviceId/$deviceId');
        print('根据设备ID获取报警响应: ${response.statusCode}');
        print('根据设备ID获取报警响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('根据设备ID获取报警错误: $e');
      }
      rethrow;
    }
  }

  // 获取用户信息
  Future<Map<String, dynamic>> getUserInfo(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/getInfo'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('用户信息请求: ${response.statusCode}');
        print('用户信息响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户信息错误: $e');
      }
      throw Exception('获取用户信息失败');
    }
  }

  // 获取用户个人信息
  Future<Map<String, dynamic>> getUserProfile(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/user/profile'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户个人信息错误: $e');
      }
      throw Exception('获取用户个人信息失败: $e');
    }
  }

  // 修改用户个人信息
  Future<Map<String, dynamic>> updateUserProfile(
    String token,
    Map<String, dynamic> userData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/user/profile'),
        headers: _headersWithToken(token),
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改用户信息错误: $e');
      }
      throw Exception('修改用户信息失败: $e');
    }
  }

  // 修改用户密码
  Future<Map<String, dynamic>> updateUserPassword(
    String token,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/user/profile/updatePwd'),
        headers: _headersWithToken(token),
        body: jsonEncode({
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改密码错误: $e');
      }
      throw Exception('修改密码失败: $e');
    }
  }

  // ==================== 用户管理接口 ====================

  // 获取用户列表
  Future<Map<String, dynamic>> getUserList(
    String token, {
    int pageNum = 1,
    int pageSize = 10,
    String? userName,
    String? phonenumber,
    String? status,
    int? deptId,
  }) async {
    try {
      final queryParams = {
        'pageNum': pageNum.toString(),
        'pageSize': pageSize.toString(),
      };

      if (userName != null && userName.isNotEmpty) {
        queryParams['userName'] = userName;
      }
      if (phonenumber != null && phonenumber.isNotEmpty) {
        queryParams['phonenumber'] = phonenumber;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (deptId != null) {
        queryParams['deptId'] = deptId.toString();
      }

      final uri = Uri.parse(
        '$baseUrl/system/user/list',
      ).replace(queryParameters: queryParams);

      final response = await _client.get(
        uri,
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户列表错误: $e');
      }
      throw Exception('获取用户列表失败: $e');
    }
  }

  // 获取用户详细信息
  Future<Map<String, dynamic>> getUserDetail(String token, int userId) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/user/$userId'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户详情错误: $e');
      }
      throw Exception('获取用户详情失败: $e');
    }
  }

  // 添加用户
  Future<Map<String, dynamic>> addUser(
    String token,
    Map<String, dynamic> userData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/system/user'),
        headers: _headersWithToken(token),
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('添加用户错误: $e');
      }
      throw Exception('添加用户失败: $e');
    }
  }

  // 修改用户
  Future<Map<String, dynamic>> updateUser(
    String token,
    Map<String, dynamic> userData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/user'),
        headers: _headersWithToken(token),
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改用户错误: $e');
      }
      throw Exception('修改用户失败: $e');
    }
  }

  // 删除用户
  Future<Map<String, dynamic>> deleteUser(String token, int userId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/system/user/$userId'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除用户错误: $e');
      }
      throw Exception('删除用户失败: $e');
    }
  }

  // 修改用户状态
  Future<Map<String, dynamic>> changeUserStatus(
    String token,
    int userId,
    String status,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/user/changeStatus'),
        headers: _headersWithToken(token),
        body: jsonEncode({'userId': userId, 'status': status}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改用户状态错误: $e');
      }
      throw Exception('修改用户状态失败: $e');
    }
  }

  // 重置用户密码
  Future<Map<String, dynamic>> resetUserPassword(
    String token,
    int userId,
    String password,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/user/resetPwd'),
        headers: _headersWithToken(token),
        body: jsonEncode({'userId': userId, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('重置用户密码错误: $e');
      }
      throw Exception('重置用户密码失败: $e');
    }
  }

  // 获取部门树
  Future<Map<String, dynamic>> getDeptTree(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/user/deptTree'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取部门树错误: $e');
      }
      throw Exception('获取部门树失败: $e');
    }
  }

  // 获取岗位列表
  Future<Map<String, dynamic>> getPostList(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/post/list'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取岗位列表错误: $e');
      }
      throw Exception('获取岗位列表失败: $e');
    }
  }

  // 获取角色列表
  Future<Map<String, dynamic>> getRoleList(
    String token, {
    String? roleName,
    String? roleKey,
    String? status,
    int pageNum = 1,
    int pageSize = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'pageNum': pageNum.toString(),
        'pageSize': pageSize.toString(),
      };

      if (roleName != null && roleName.isNotEmpty) {
        queryParams['roleName'] = roleName;
      }
      if (roleKey != null && roleKey.isNotEmpty) {
        queryParams['roleKey'] = roleKey;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final uri = Uri.parse(
        '$baseUrl/system/role/list',
      ).replace(queryParameters: queryParams);

      final response = await _client.get(
        uri,
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取角色列表错误: $e');
      }
      throw Exception('获取角色列表失败: $e');
    }
  }

  // 添加角色
  Future<Map<String, dynamic>> addRole(
    String token,
    Map<String, dynamic> roleData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/system/role'),
        headers: _headersWithToken(token),
        body: jsonEncode(roleData),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('添加角色错误: $e');
      }
      throw Exception('添加角色失败: $e');
    }
  }

  // 更新角色
  Future<Map<String, dynamic>> updateRole(
    String token,
    int roleId,
    Map<String, dynamic> roleData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/role'),
        headers: _headersWithToken(token),
        body: jsonEncode({...roleData, 'roleId': roleId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('更新角色错误: $e');
      }
      throw Exception('更新角色失败: $e');
    }
  }

  // 删除角色
  Future<Map<String, dynamic>> deleteRole(
    String token,
    List<int> roleIds,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/system/role/${roleIds.join(',')}'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除角色错误: $e');
      }
      throw Exception('删除角色失败: $e');
    }
  }

  // 修改角色状态
  Future<Map<String, dynamic>> changeRoleStatus(
    String token,
    int roleId,
    String status,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/system/role/changeStatus'),
        headers: _headersWithToken(token),
        body: jsonEncode({'roleId': roleId, 'status': status}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改角色状态错误: $e');
      }
      throw Exception('修改角色状态失败: $e');
    }
  }

  // 获取菜单树
  Future<Map<String, dynamic>> getMenuTree(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/menu/treeselect'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取菜单树错误: $e');
      }
      throw Exception('获取菜单树失败: $e');
    }
  }

  // 获取部门树
  // 获取部门选择树
  Future<Map<String, dynamic>> getDeptSelectTree(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/system/dept/treeselect'),
        headers: _headersWithToken(token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取部门树错误: $e');
      }
      throw Exception('获取部门树失败: $e');
    }
  }

  // 上传用户头像
  Future<Map<String, dynamic>> uploadAvatar(
    String token,
    String filePath,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/system/user/profile/avatar'),
      );

      request.headers.addAll(_headersWithToken(token));
      request.files.add(
        await http.MultipartFile.fromPath('avatarfile', filePath),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('上传头像错误: $e');
      }
      throw Exception('上传头像失败: $e');
    }
  }

  // 退出登录
  Future<Map<String, dynamic>> logout(String token) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/logout'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('退出登录请求: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'code': response.statusCode, 'msg': '退出登录失败'};
      }
    } catch (e) {
      if (kDebugMode) {
        print('退出登录错误: $e');
      }
      return {'code': 500, 'msg': '网络错误'};
    }
  }

  // 获取设备列表
  Future<Map<String, dynamic>> getDeviceList(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/device/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('设备列表请求: ${response.statusCode}');
        print('设备列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取设备列表错误: $e');
      }
      throw Exception('获取设备列表失败: $e');
    }
  }

  // 获取基桩列表
  Future<Map<String, dynamic>> getPileList(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/pile/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('基桩列表请求: ${response.statusCode}');
        print('基桩列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取基桩列表错误: $e');
      }
      throw Exception('获取基桩列表失败: $e');
    }
  }

  // 获取设备完整数据（设备、基桩、点位）
  Future<Map<String, dynamic>> getDeviceFullData(
    String token,
    String deviceId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/ws/device/$deviceId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('设备完整数据请求: ${response.statusCode}');
        print('设备完整数据响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取设备完整数据错误: $e');
      }
      throw Exception('获取设备完整数据失败: $e');
    }
  }

  // 广播设备数据更新
  Future<Map<String, dynamic>> broadcastDeviceData(
    String token,
    String deviceId,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/ws/broadcast/$deviceId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('广播设备数据请求: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('广播设备数据错误: $e');
      }
      throw Exception('广播设备数据失败: $e');
    }
  }

  // 新增基桩
  Future<Map<String, dynamic>> addPile(
    String token,
    Map<String, dynamic> pileData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/pile'),
        headers: _headersWithToken(token),
        body: jsonEncode(pileData),
      );

      if (kDebugMode) {
        print('新增基桩请求: ${response.statusCode}');
        print('新增基桩响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('新增基桩错误: $e');
      }
      throw Exception('新增基桩失败: $e');
    }
  }

  // 更新基桩
  Future<Map<String, dynamic>> updatePile(
    String token,
    Map<String, dynamic> pileData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/pile'),
        headers: _headersWithToken(token),
        body: jsonEncode(pileData),
      );

      if (kDebugMode) {
        print('更新基桩请求: ${response.statusCode}');
        print('更新基桩响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('更新基桩错误: $e');
      }
      throw Exception('更新基桩失败: $e');
    }
  }

  // 删除基桩
  Future<Map<String, dynamic>> deletePile(String token, String pileId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/pile/$pileId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除基桩请求: ${response.statusCode}');
        print('删除基桩响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除基桩错误: $e');
      }
      throw Exception('删除基桩失败: $e');
    }
  }

  // 获取设备统计数据
  Future<Map<String, dynamic>> getDeviceStatistics(String token) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/device/statistics'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('设备统计请求: ${response.statusCode}');
        print('设备统计响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取设备统计错误: $e');
      }
      throw Exception('获取设备统计失败: $e');
    }
  }

  // 获取基桩详情
  Future<Map<String, dynamic>> getPileDetail(
    String token,
    String pileId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/pile/$pileId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取基桩详情请求: ${response.statusCode}');
        print('获取基桩详情响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取基桩详情错误: $e');
      }
      throw Exception('获取基桩详情失败: $e');
    }
  }

  // 导出基桩数据
  Future<Map<String, dynamic>> exportPileData(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/pile/export';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.post(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('导出基桩数据请求: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        return {'code': 200, 'msg': '导出成功', 'data': response.bodyBytes};
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('导出基桩数据错误: $e');
      }
      throw Exception('导出基桩数据失败: $e');
    }
  }

  // 获取基桩室内环境历史数据
  Future<Map<String, dynamic>> getPileIndoorHistory(
    String token,
    String pileId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/pile/indoor/history/$pileId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取基桩室内环境历史数据请求: ${response.statusCode}');
        print('获取基桩室内环境历史数据响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取基桩室内环境历史数据错误: $e');
      }
      throw Exception('获取基桩室内环境历史数据失败: $e');
    }
  }

  // 获取设备油量历史数据
  Future<Map<String, dynamic>> getDeviceOilHistory(
    String token,
    String deviceId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/device/oil/history/$deviceId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取设备油量历史数据请求: ${response.statusCode}');
        print('获取设备油量历史数据响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取设备油量历史数据错误: $e');
      }
      throw Exception('获取设备油量历史数据失败: $e');
    }
  }

  // 添加设备
  Future<Map<String, dynamic>> addDevice(
    String token,
    Map<String, dynamic> deviceData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/device'),
        headers: _headersWithToken(token),
        body: jsonEncode(deviceData),
      );

      if (kDebugMode) {
        print('添加设备请求: ${response.statusCode}');
        print('添加设备响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('添加设备错误: $e');
      }
      throw Exception('添加设备失败: $e');
    }
  }

  // 更新设备
  Future<Map<String, dynamic>> updateDevice(
    String token,
    String deviceId,
    Map<String, dynamic> deviceData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/device'),
        headers: _headersWithToken(token),
        body: jsonEncode({...deviceData, 'deviceId': deviceId}),
      );

      if (kDebugMode) {
        print('更新设备请求: ${response.statusCode}');
        print('更新设备响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('更新设备错误: $e');
      }
      throw Exception('更新设备失败: $e');
    }
  }

  // 删除设备
  Future<Map<String, dynamic>> deleteDevice(
    String token,
    String deviceId,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/device/$deviceId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除设备请求: ${response.statusCode}');
        print('删除设备响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除设备错误: $e');
      }
      throw Exception('删除设备失败: $e');
    }
  }

  // 批量删除设备
  Future<Map<String, dynamic>> batchDeleteDevices(
    String token,
    List<String> deviceIds,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/device/${deviceIds.join(',')}'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('批量删除设备请求: ${response.statusCode}');
        print('批量删除设备响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('批量删除设备错误: $e');
      }
      throw Exception('批量删除设备失败: $e');
    }
  }

  // 导出设备数据
  Future<Map<String, dynamic>> exportDevices(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/device/export';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.post(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('导出设备数据请求: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        return {'code': 200, 'msg': '导出成功', 'data': response.bodyBytes};
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('导出设备数据错误: $e');
      }
      throw Exception('导出设备数据失败: $e');
    }
  }

  // 获取设备分组列表
  Future<Map<String, dynamic>> getDeviceGroups(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/group/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取设备分组列表请求: ${response.statusCode}');
        print('获取设备分组列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取设备分组列表错误: $e');
      }
      throw Exception('获取设备分组列表失败: $e');
    }
  }

  // 添加设备分组
  Future<Map<String, dynamic>> addDeviceGroup(
    String token,
    Map<String, dynamic> groupData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/group'),
        headers: _headersWithToken(token),
        body: jsonEncode(groupData),
      );

      if (kDebugMode) {
        print('添加设备分组请求: ${response.statusCode}');
        print('添加设备分组响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('添加设备分组错误: $e');
      }
      throw Exception('添加设备分组失败: $e');
    }
  }

  // 更新设备分组
  Future<Map<String, dynamic>> updateDeviceGroup(
    String token,
    String groupId,
    Map<String, dynamic> groupData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/group'),
        headers: _headersWithToken(token),
        body: jsonEncode({...groupData, 'groupId': groupId}),
      );

      if (kDebugMode) {
        print('更新设备分组请求: ${response.statusCode}');
        print('更新设备分组响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('更新设备分组错误: $e');
      }
      throw Exception('更新设备分组失败: $e');
    }
  }

  // 删除设备分组
  Future<Map<String, dynamic>> deleteDeviceGroup(
    String token,
    String groupId,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/group/$groupId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除设备分组请求: ${response.statusCode}');
        print('删除设备分组响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除设备分组错误: $e');
      }
      throw Exception('删除设备分组失败: $e');
    }
  }

  // 获取点位列表
  Future<Map<String, dynamic>> getPointList(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/point/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取点位列表请求: ${response.statusCode}');
        print('获取点位列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取点位列表错误: $e');
      }
      throw Exception('获取点位列表失败: $e');
    }
  }

  // 获取点位详情
  Future<Map<String, dynamic>> getPointDetail(
    String token,
    String pointId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/point/$pointId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取点位详情请求: ${response.statusCode}');
        print('获取点位详情响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取点位详情错误: $e');
      }
      throw Exception('获取点位详情失败: $e');
    }
  }

  // 获取点位传感器数据
  Future<Map<String, dynamic>> getPointSensorData(
    String token,
    String pointId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/point/sensor/$pointId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取点位传感器数据请求: ${response.statusCode}');
        print('获取点位传感器数据响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取点位传感器数据错误: $e');
      }
      throw Exception('获取点位传感器数据失败: $e');
    }
  }

  // 新增点位
  Future<Map<String, dynamic>> addPoint(
    String token,
    Map<String, dynamic> pointData,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/point'),
        headers: _headersWithToken(token),
        body: jsonEncode(pointData),
      );

      if (kDebugMode) {
        print('新增点位请求: ${response.statusCode}');
        print('新增点位响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('新增点位错误: $e');
      }
      throw Exception('新增点位失败: $e');
    }
  }

  // 修改点位
  Future<Map<String, dynamic>> updatePoint(
    String token,
    Map<String, dynamic> pointData,
  ) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/device/point'),
        headers: _headersWithToken(token),
        body: jsonEncode(pointData),
      );

      if (kDebugMode) {
        print('修改点位请求: ${response.statusCode}');
        print('修改点位响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('修改点位错误: $e');
      }
      throw Exception('修改点位失败: $e');
    }
  }

  // 删除点位
  Future<Map<String, dynamic>> deletePoint(String token, String pointId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/point/$pointId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除点位请求: ${response.statusCode}');
        print('删除点位响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除点位错误: $e');
      }
      throw Exception('删除点位失败: $e');
    }
  }

  // 获取点位历史数据（传感器数据）
  Future<Map<String, dynamic>> getPointHistoryData(
    String token, {
    required String pointId,
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/sensorData/list';
      Map<String, dynamic> queryParams = {'pointId': pointId, ...?params};

      final filteredParams = queryParams.entries
          .where((entry) => entry.value != null)
          .map(
            (entry) =>
                '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
          )
          .join('&');

      if (filteredParams.isNotEmpty) {
        url += '?$filteredParams';
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取点位历史数据请求: $url');
        print('获取点位历史数据响应: ${response.statusCode}');
        print('获取点位历史数据响应体: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取点位历史数据错误: $e');
      }
      throw Exception('获取点位历史数据失败: $e');
    }
  }

  // 获取用户设备分组关联列表
  Future<Map<String, dynamic>> getUserGroupList(
    String token, {
    Map<String, dynamic>? params,
  }) async {
    try {
      String url = '$baseUrl/device/user/group/list';
      if (params != null && params.isNotEmpty) {
        final queryParams = params.entries
            .where((entry) => entry.value != null)
            .map(
              (entry) =>
                  '${entry.key}=${Uri.encodeComponent(entry.value.toString())}',
            )
            .join('&');
        if (queryParams.isNotEmpty) {
          url += '?$queryParams';
        }
      }

      final response = await _client.get(
        Uri.parse(url),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取用户分组关联列表请求: ${response.statusCode}');
        print('获取用户分组关联列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户分组关联列表错误: $e');
      }
      throw Exception('获取用户分组关联列表失败: $e');
    }
  }

  // 批量保存用户设备分组关联
  Future<Map<String, dynamic>> batchSaveUserGroup(
    String token,
    List<Map<String, dynamic>> userGroupList,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/device/user/group/batchSave'),
        headers: _headersWithToken(token),
        body: jsonEncode(userGroupList),
      );

      if (kDebugMode) {
        print('批量保存用户分组关联请求: ${response.statusCode}');
        print('批量保存用户分组关联响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('批量保存用户分组关联错误: $e');
      }
      throw Exception('批量保存用户分组关联失败: $e');
    }
  }

  // 删除设备分组的所有关联用户
  Future<Map<String, dynamic>> deleteUserGroupByGroupId(
    String token,
    String groupId,
  ) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/device/user/group/deleteByGroupId/$groupId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('删除分组关联用户请求: ${response.statusCode}');
        print('删除分组关联用户响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('删除分组关联用户错误: $e');
      }
      throw Exception('删除分组关联用户失败: $e');
    }
  }

  // 获取用户关联的设备分组ID列表
  Future<Map<String, dynamic>> getGroupIdsByUserId(
    String token,
    String userId,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/device/user/group/groupIds/$userId'),
        headers: _headersWithToken(token),
      );

      if (kDebugMode) {
        print('获取用户分组ID列表请求: ${response.statusCode}');
        print('获取用户分组ID列表响应: ${response.body}');
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('获取用户分组ID列表错误: $e');
      }
      throw Exception('获取用户分组ID列表失败: $e');
    }
  }

  // 释放资源
  void dispose() {
    _client.close();
  }
}

// 验证码响应模型
class CaptchaResponse {
  final bool captchaEnabled;
  final String img;
  final String uuid;
  final int code;

  CaptchaResponse({
    required this.captchaEnabled,
    required this.img,
    required this.uuid,
    required this.code,
  });

  factory CaptchaResponse.fromJson(Map<String, dynamic> json) {
    return CaptchaResponse(
      captchaEnabled: json['captchaEnabled'] ?? true,
      img: json['img'] ?? '',
      uuid: json['uuid'] ?? '',
      code: json['code'] ?? 200,
    );
  }
}
