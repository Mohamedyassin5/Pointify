import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'login_page.dart';
import 'signup_page.dart';
import '../../admin/admin_home_page.dart';
import '../../user/user_home_page.dart';

class AuthWrapper extends StatefulWidget {
  final AuthService authService;

  const AuthWrapper({
    super.key,
    required this.authService,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showLogin = true;

  void _toggleAuthPage() {
    setState(() {
      _showLogin = !_showLogin;
    });
  }

  void _handleLogin(String email, String password) async {
    final success = await widget.authService.login(email, password);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.authService.error ?? 'Login failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleSignup(user) async {
    final success = await widget.authService.signup(user);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.authService.error ?? 'Signup failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes
    return AnimatedBuilder(
      animation: widget.authService,
      builder: (context, _) {
        // Show loading indicator while authenticating
        if (widget.authService.status == AuthStatus.authenticating) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If authenticated, show the appropriate home page based on user role
        if (widget.authService.isAuthenticated) {
          debugPrint('AuthWrapper: User is authenticated');
          debugPrint('AuthWrapper: isAdmin = ${widget.authService.isAdmin}');
          
          if (widget.authService.isAdmin) {
            debugPrint('AuthWrapper: Routing to AdminHomePage');
            return AdminHomePage(authService: widget.authService);
          } else {
            debugPrint('AuthWrapper: Routing to UserHomePage');
            return UserHomePage(authService: widget.authService);
          }
        }

        // If not authenticated, show login or signup page
        return _showLogin
            ? LoginPage(
                onLogin: _handleLogin,
                onNavigateToSignup: _toggleAuthPage,
              )
            : SignupPage(
                onSignup: _handleSignup,
                onNavigateToLogin: _toggleAuthPage,
              );
      },
    );
  }
}