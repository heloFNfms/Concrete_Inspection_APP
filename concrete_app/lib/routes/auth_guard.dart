import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthGuard extends StatefulWidget {
  final Widget child;
  final bool requireAuth;
  final String redirectRoute;

  const AuthGuard({
    Key? key,
    required this.child,
    this.requireAuth = true,
    this.redirectRoute = '/login',
  }) : super(key: key);

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final user = await _authService.checkAuth();
    setState(() {
      _isAuthenticated = user != null;
      _isLoading = false;
    });

    if (_shouldRedirect()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(widget.redirectRoute);
      });
    }
  }

  bool _shouldRedirect() {
    return (widget.requireAuth && !_isAuthenticated) ||
        (!widget.requireAuth && _isAuthenticated);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_shouldRedirect()) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
