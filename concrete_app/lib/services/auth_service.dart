import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static String getServerUrl() {
    if (kIsWeb) {
      return 'http://localhost:9095'; // Web环境使用相对地址
    } else if (Platform.isAndroid) {
      if (!kReleaseMode) {
        // Android调试模式使用10.0.2.2访问主机
        return 'http://10.0.2.2:9095';
      }
    }
    return 'http://192.168.5.3:9095'; // 默认使用真实服务器地址
  }

  final Dio _dio;

  static const String _storageKey = 'user';
  static const String _tokenKey = 'token';

  AuthService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: getServerUrl(),
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          responseType: ResponseType.json,
          contentType: 'application/json',
        ),
      ) {
    _log('使用服务器地址: ${_dio.options.baseUrl}');

    // 添加日志拦截器
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _log('请求: ${options.method} ${options.uri}');
          _log('请求头: ${options.headers}');
          _log('请求数据: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _log('响应: ${response.statusCode} ${response.statusMessage}');
          _log('响应数据: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _log('错误: ${error.message}');
          _log('错误详情: ${error.response?.data}');
          return handler.next(error);
        },
      ),
    );

    // 添加授权拦截器，为每个请求添加token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(_tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  // 日志工具方法
  void _log(String message) {
    if (kDebugMode) {
      developer.log('[AuthService] $message');
      print('[AuthService] $message');
    }
  }

  // 获取验证码 - 根据若依文档实现
  Future<Map<String, dynamic>> getCaptcha() async {
    try {
      _log('开始获取验证码...');

      // 若依的验证码接口通常是 /captchaImage
      final response = await _dio.get('/captchaImage');

      if (response.statusCode == 200) {
        _log('验证码获取成功: ${response.data}');

        // 处理base64图像，确保格式正确
        String imgBase64 = response.data['img'] ?? '';
        if (imgBase64.isNotEmpty) {
          // 检查并修正base64格式
          imgBase64 = _fixBase64String(imgBase64);
        }

        // 若依返回结构通常包含img(图片base64)和uuid(唯一标识)
        return {'uuid': response.data['uuid'] ?? '', 'img': imgBase64};
      }

      _log('验证码获取失败: ${response.statusCode}');
      throw Exception('获取验证码失败: 服务器响应异常');
    } catch (e) {
      _log('验证码获取异常: $e');
      throw Exception('获取验证码失败: $e');
    }
  }

  // 修复可能格式不正确的base64字符串
  String _fixBase64String(String base64Str) {
    String fixed = base64Str.trim();

    // 移除可能的前缀（如"data:image/png;base64,"）
    if (fixed.contains(',')) {
      fixed = fixed.split(',').last;
    }

    // 确保base64字符串的长度是4的倍数
    while (fixed.length % 4 != 0) {
      fixed += '=';
    }

    return fixed;
  }

  // 登录 - 严格按照若依文档实现
  Future<User> login(
    String username,
    String password,
    String code,
    String uuid,
  ) async {
    try {
      _log('尝试登录: 用户名=$username, 验证码=$code, uuid=$uuid');

      final response = await _dio.post(
        '/login',
        data: {
          'username': username,
          'password': password,
          'code': code,
          'uuid': uuid,
        },
      );

      _log('登录响应: ${response.data}');

      // 若依框架返回结构处理
      if (response.statusCode == 200) {
        // 检查业务状态码
        if (response.data['code'] == 200) {
          final token = response.data['token']?.toString() ?? '';
          if (token.isEmpty) {
            throw Exception('获取token失败');
          }

          // 保存token到本地
          await _saveToken(token);

          // 获取用户信息
          final userInfo = await _getUserInfo(token);

          // 确保类型转换正确
          final userId = userInfo['userId']?.toString() ?? '';
          final userName = userInfo['userName']?.toString() ?? username;
          String roleName = 'user';

          try {
            if (userInfo['roles'] != null &&
                userInfo['roles'] is List &&
                (userInfo['roles'] as List).isNotEmpty) {
              roleName = userInfo['roles'][0]['roleName']?.toString() ?? 'user';
            }
          } catch (e) {
            _log('解析角色信息失败: $e');
          }

          final user = User(
            id: userId,
            username: userName,
            token: token,
            role: roleName,
          );

          // 保存用户信息
          await _saveUserToStorage(user);
          _log('登录成功: ${user.username}');
          return user;
        } else {
          _log('登录失败: ${response.data['msg']}');
          throw Exception(response.data['msg'] ?? '登录失败');
        }
      }

      _log('登录失败: 服务器响应异常 ${response.statusCode}');
      throw Exception('登录失败: 服务器响应异常');
    } catch (e) {
      _log('登录异常: $e');
      throw Exception('登录失败: $e');
    }
  }

  // 获取用户信息
  Future<Map<String, dynamic>> _getUserInfo(String token) async {
    try {
      _log('获取用户信息...');

      final response = await _dio.get(
        '/getInfo',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['code'] == 200) {
        _log('用户信息获取成功');
        // 若依返回的user可能是null，确保返回Map
        return response.data['user'] ?? {};
      } else {
        _log('用户信息获取失败: ${response.data['msg'] ?? "未知错误"}');
        return {};
      }
    } catch (e) {
      _log('获取用户信息异常: $e');
      return {};
    }
  }

  // 保存token
  Future<void> _saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      _log('Token已保存到本地存储');
    } catch (e) {
      _log('保存Token异常: $e');
    }
  }

  // 检查登录状态
  Future<User?> checkAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_storageKey);

      if (token != null && token.isNotEmpty && userJson != null) {
        // 验证token有效性
        final isValid = await _validateToken(token);
        if (!isValid) {
          _log('Token无效，清除本地存储');
          await logout();
          return null;
        }

        final user = User.fromJson(jsonDecode(userJson));
        _log('已从本地存储加载用户: ${user.username}');
        return user;
      }
      _log('本地存储中没有用户信息');
      return null;
    } catch (e) {
      _log('检查认证状态异常: $e');
      return null;
    }
  }

  // 验证token有效性
  Future<bool> _validateToken(String token) async {
    try {
      final response = await _dio.get(
        '/getInfo',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200 && response.data['code'] == 200;
    } catch (e) {
      _log('验证Token异常: $e');
      return false;
    }
  }

  // 退出登录
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      if (token != null && token.isNotEmpty) {
        _log('尝试从服务器登出');
        try {
          await _dio.post(
            '/logout',
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );
          _log('服务器登出成功');
        } catch (e) {
          _log('服务器登出失败: $e');
        }
      }

      // 无论服务器登出成功与否，都清除本地存储
      await prefs.remove(_storageKey);
      await prefs.remove(_tokenKey);
      _log('本地用户信息已清除');
    } catch (e) {
      _log('登出异常: $e');
    }
  }

  // 保存用户信息到本地存储
  Future<void> _saveUserToStorage(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(user.toJson()));
      _log('用户信息已保存到本地存储');
    } catch (e) {
      _log('保存用户信息到本地存储异常: $e');
    }
  }
}
