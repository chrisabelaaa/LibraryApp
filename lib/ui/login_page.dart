import 'package:flutter/material.dart';
import 'package:libary/services/api_service.dart';
import 'package:libary/ui/dashboard.dart';
import 'package:libary/ui/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _showError = false;
  bool _obscure = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final user = _emailController.text.trim();
    final pass = _passwordController.text;

    setState(() {
      _showError = false;
      _errorMessage = '';
    });

    try {
      final result = await _apiService.login(user, pass);

      debugPrint('Result type: ${result.runtimeType}');
      debugPrint('Result data: $result');

      if (result is Map<String, dynamic>) {
        final code = result['code'];
        final status = result['status'];
        final data = result['data'];

        final message = (result['message'] ?? data).toString().trim();

        if (code == 200 && status == true) {
          final token = data != null ? data['token'] : null;
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(
                themeMode: ThemeMode.light,
                onToggleTheme: () {},
              ),
            ),
          );
        } else {
          debugPrint('Login failed: code=$code, status=$status, data=$data, message=$message');
          setState(() {
            _showError = true;
            _errorMessage = message;
          });
        }
      } else {
        setState(() {
          _showError = true;
          _errorMessage = 'Gagal! Format respons API tidak valid.';
        });
      }
    } catch (e) {
      debugPrint('Exception during login: $e');
      setState(() {
        _showError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/libary_login.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.45)),

          // Title
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Text(
                  'Library Management System',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    shadows: const [
                      Shadow(blurRadius: 6, color: Colors.black54, offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Login Card
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 6,
                color: const Color(0xFFF2F2F2),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Librarian Login Form',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextField(
                        controller: _emailController,
                        decoration: _fieldDecoration('Email'),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      // Password
                      TextField(
                        controller: _passwordController,
                        decoration: _fieldDecoration('Password').copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                          ),
                        ),
                        obscureText: _obscure,
                        onSubmitted: (_) => _onLogin(),
                      ),
                      const SizedBox(height: 16),

                      // Login Button
                      Row(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD9534F),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            onPressed: _onLogin,
                            child: const Text('Login'),
                          ),
                          const SizedBox(width: 16),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegisterPage()),
                              );
                            },
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                color: Color(0xFFD81B60),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Error Banner
                      if (_showError) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCE8B2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFF2D184)),
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text( // Tambahkan const karena nilainya statis
                                'Invalid! ',

                                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text(
                                _errorMessage,
                                style: const TextStyle(color: Color(0xFFD9534F), fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Footer
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                '© All rights reserved — Library System',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  shadows: const [Shadow(blurRadius: 4, color: Colors.black45)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    const red = Color(0xFFD9534F);
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: red, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }
}