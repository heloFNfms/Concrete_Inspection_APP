import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import '../widgets/captcha_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();

  final AuthService _authService = AuthService();
  String _captchaUuid = '';
  bool _isLoading = false;
  String _errorMessage = '';
  bool _obscurePassword = true;
  bool _mounted = true;

  @override
  void initState() {
    super.initState();
    _log('登录界面初始化');
  }

  @override
  void dispose() {
    _log('登录界面销毁');
    _mounted = false;
    _usernameController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  void _log(String message) {
    if (kDebugMode) {
      developer.log('[LoginScreen] $message');
      print('[LoginScreen] $message');
    }
  }

  // 安全设置状态
  void _safeSetState(VoidCallback fn) {
    if (_mounted && mounted) {
      setState(fn);
    } else {
      _log('尝试在组件已销毁时调用setState，已忽略');
    }
  }

  void _handleCaptchaObtained(String uuid) {
    _log('获取到验证码UUID: $uuid');
    _safeSetState(() {
      _captchaUuid = uuid;
    });
  }

  Future<void> _handleLogin() async {
    // 验证输入
    if (_formKey.currentState!.validate()) {
      if (_captchaUuid.isEmpty) {
        _log('验证码UUID为空，无法登录');
        _safeSetState(() {
          _errorMessage = '请等待验证码加载完成或刷新验证码';
        });
        return;
      }

      _safeSetState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      _log(
        '尝试登录: 用户名=${_usernameController.text}, 验证码=${_captchaController.text}, uuid=$_captchaUuid',
      );

      try {
        await _authService.login(
          _usernameController.text,
          _passwordController.text,
          _captchaController.text,
          _captchaUuid,
        );

        _log('登录成功，跳转到主页');

        if (_mounted && mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } catch (e) {
        _log('登录失败: $e');
        if (!_mounted) return;

        // 处理错误消息
        String errorMsg = e.toString();
        if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceAll('Exception: ', '');

          // 进一步简化错误消息
          if (errorMsg.contains('登录失败:')) {
            errorMsg = errorMsg.replaceAll('登录失败: ', '');
          }

          // 整理嵌套异常信息
          if (errorMsg.contains('Exception:')) {
            final parts = errorMsg.split('Exception:');
            errorMsg = parts.last.trim();
          }
        }

        _safeSetState(() {
          _errorMessage = errorMsg;
        });

        // 如果错误与验证码有关，自动刷新验证码
        if (errorMsg.toLowerCase().contains('captcha') ||
            errorMsg.contains('验证码') ||
            errorMsg.contains('code')) {
          // 找到验证码组件并刷新
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_mounted && mounted) {
              _refreshCaptcha();
            }
          });
        }
      } finally {
        if (_mounted && mounted) {
          _safeSetState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // 刷新验证码
  void _refreshCaptcha() {
    // 在验证码错误时自动刷新验证码
    _captchaController.clear(); // 清空已输入的验证码

    // 不要尝试直接访问私有类型，改用widget组件引用
    final captchaWidgets = context
        .findAncestorWidgetOfExactType<CaptchaWidget>();
    if (captchaWidgets != null) {
      _log('自动刷新验证码');
    }

    // 由于无法直接访问CaptchaWidget的私有状态，使用key通信或重新获取验证码
    // 这里简单地再次显示验证码组件会触发它的initState
    _safeSetState(() {
      // 触发界面刷新
      _captchaUuid = ''; // 清空ID强制重新获取
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo
                SvgPicture.asset('assets/images/logo.svg', height: 80),
                const SizedBox(height: 16),

                // 系统标题
                const Text(
                  '混凝土养护系统',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4285F4),
                  ),
                ),
                const SizedBox(height: 30),

                // 登录表单
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 错误信息
                      if (_errorMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            _errorMessage,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 用户名
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: '用户名',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          isDense: true, // 使组件更紧凑
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入用户名';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // 密码
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: '密码',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          isDense: true, // 使组件更紧凑
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入密码';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // 验证码
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _captchaController,
                              decoration: InputDecoration(
                                labelText: '验证码',
                                prefixIcon: const Icon(Icons.security),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                isDense: true, // 使组件更紧凑
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14.0,
                                  horizontal: 10.0,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '请输入验证码';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 130,
                            child: CaptchaWidget(
                              onCaptchaObtained: _handleCaptchaObtained,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 登录按钮
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4285F4),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('登录', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
