import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class CaptchaWidget extends StatefulWidget {
  final Function(String) onCaptchaObtained;

  const CaptchaWidget({Key? key, required this.onCaptchaObtained})
    : super(key: key);

  @override
  State<CaptchaWidget> createState() => _CaptchaWidgetState();
}

class _CaptchaWidgetState extends State<CaptchaWidget> {
  final AuthService _authService = AuthService();
  String _captchaImageBase64 = '';
  String _captchaUuid = '';
  bool _isLoading = true;
  String _errorMessage = '';
  bool _mounted = true; // 追踪组件是否已挂载
  int _retryCount = 0;
  static const int _maxRetries = 3;

  @override
  void initState() {
    super.initState();
    _log('初始化验证码组件');
    _refreshCaptcha();
  }

  @override
  void dispose() {
    _log('验证码组件销毁');
    _mounted = false;
    super.dispose();
  }

  void _log(String message) {
    if (kDebugMode) {
      developer.log('[CaptchaWidget] $message');
      print('[CaptchaWidget] $message');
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

  Future<void> _refreshCaptcha() async {
    _safeSetState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    _log('刷新验证码...尝试次数: $_retryCount');

    try {
      final captchaData = await _authService.getCaptcha();

      _log(
        '获取验证码结果: uuid=${captchaData['uuid']}, 图像长度=${captchaData['img']?.length ?? 0}',
      );

      if (!_mounted) return; // 防止组件销毁后继续执行

      _safeSetState(() {
        _captchaUuid = captchaData['uuid'] ?? '';
        _captchaImageBase64 = captchaData['img'] ?? '';
        _isLoading = false;
        _retryCount = 0; // 重置重试计数
      });

      if (_captchaUuid.isNotEmpty) {
        _log('验证码UUID: $_captchaUuid');
        widget.onCaptchaObtained(_captchaUuid);
      } else {
        _log('验证码UUID为空');
        _safeSetState(() {
          _errorMessage = '验证码获取失败: UUID为空';
        });
      }
    } catch (e) {
      _log('验证码获取失败: $e');
      if (!_mounted) return; // 防止组件销毁后继续执行

      _safeSetState(() {
        _isLoading = false;
        _errorMessage = '验证码加载失败';
      });

      // 自动重试，但限制重试次数
      if (_retryCount < _maxRetries) {
        _retryCount++;
        _log('自动重试 $_retryCount/$_maxRetries...');
        await Future.delayed(const Duration(seconds: 2));
        if (_mounted && mounted) {
          _refreshCaptcha();
        }
      }
    }
  }

  // 尝试解码base64图像
  Widget _buildCaptchaImage() {
    try {
      if (_captchaImageBase64.isEmpty) {
        return Center(
          child: Text(
            '验证码为空',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        );
      }

      // 尝试解码base64
      Uint8List imageBytes;
      try {
        imageBytes = base64Decode(_captchaImageBase64);
      } catch (e) {
        _log('Base64解码失败: $e');
        return Center(
          child: Text(
            '验证码格式错误',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        );
      }

      return Image.memory(
        imageBytes,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          _log('验证码图像解码失败: $error');
          return Center(
            child: Text(
              '验证码解析失败，点击重试',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          );
        },
      );
    } catch (e) {
      _log('渲染验证码异常: $e');
      return Center(
        child: Text(
          '验证码显示错误',
          style: TextStyle(fontSize: 12, color: Colors.red.shade700),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: _isLoading
                ? const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _errorMessage.isNotEmpty
                ? GestureDetector(
                    onTap: _refreshCaptcha,
                    child: Center(
                      child: Text(
                        _errorMessage + '，点击重试',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: _refreshCaptcha,
                    child: _buildCaptchaImage(),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.refresh, size: 20),
          onPressed: _refreshCaptcha,
          tooltip: '刷新验证码',
          color: Colors.blue,
        ),
      ],
    );
  }
}
