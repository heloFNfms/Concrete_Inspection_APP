import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;
  String? get token => _token;

  // 初始化，检查是否已登录
  Future<void> init() async {
    _setLoading(true);
    try {
      // 检查本地存储的token
      final savedToken = await _storageService.getString('auth_token');
      final savedUserId = await _storageService.getString('user_id');
      final savedUserName = await _storageService.getString('user_name');

      if (savedToken != null && savedToken.isNotEmpty) {
        _token = savedToken;

        // 尝试验证token是否有效
        try {
          await getUserInfo();
          _isLoggedIn = true;
          debugPrint('AuthProvider初始化成功，用户已登录');
        } catch (e) {
          // token无效，清除本地存储和内存状态
          debugPrint('Token验证失败: $e');
          await _clearStoredAuth();
          _token = null;
          _user = null;
          _isLoggedIn = false;
        }
      } else {
        _isLoggedIn = false;
      }
    } catch (e) {
      debugPrint('初始化失败: $e');
      _isLoggedIn = false;
    } finally {
      _setLoading(false);
    }
  }

  // 登录
  Future<bool> login({
    required String username,
    required String password,
    String? code,
    String? uuid,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.login(
        username: username,
        password: password,
        code: code,
        uuid: uuid,
      );

      if (response['code'] == 200) {
        _token = response['token'];

        // 登录成功后获取用户信息
        await getUserInfo();

        // 保存登录信息到本地存储
        await _saveAuthToStorage();

        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _setError(response['msg'] ?? '登录失败');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 获取用户信息
  Future<void> getUserInfo() async {
    if (_token == null) return;

    try {
      final response = await _apiService.getUserInfo(_token!);
      if (response['code'] == 200) {
        _user = User.fromJson(response['user'] ?? response['data'] ?? {});
        notifyListeners();
      }
    } catch (e) {
      debugPrint('获取用户信息失败: $e');
    }
  }

  // 退出登录
  Future<void> logout() async {
    _setLoading(true);
    try {
      if (_token != null) {
        await _apiService.logout(_token!);
      }
    } catch (e) {
      debugPrint('退出登录失败: $e');
    } finally {
      // 清除本地存储
      await _clearStoredAuth();

      _user = null;
      _token = null;
      _isLoggedIn = false;
      _setLoading(false);
    }
  }

  // 获取验证码
  Future<Map<String, dynamic>> getCaptcha() async {
    try {
      return await _apiService.getCaptcha();
    } catch (e) {
      throw Exception('获取验证码失败: $e');
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // 保存认证信息到本地存储
  Future<void> _saveAuthToStorage() async {
    if (_token != null) {
      await _storageService.setString('auth_token', _token!);
    }
    if (_user != null) {
      await _storageService.setString('user_id', _user!.userId);
      await _storageService.setString('user_name', _user!.userName);
      await _storageService.setString('nick_name', _user!.nickName);
      if (_user!.avatar != null) {
        await _storageService.setString('user_avatar', _user!.avatar!);
      }
    }
  }

  // 清除本地存储的认证信息
  Future<void> _clearStoredAuth() async {
    await _storageService.remove('auth_token');
    await _storageService.remove('user_id');
    await _storageService.remove('user_name');
    await _storageService.remove('nick_name');
    await _storageService.remove('user_avatar');
  }
}
