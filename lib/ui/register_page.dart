import 'package:flutter/material.dart';
import 'package:libary/services/api_service.dart';
import 'package:libary/ui/dashboard.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _showError = false;
  bool _obscure = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (nama.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _showError = true;
        _errorMessage = 'Semua field harus diisi';
      });
      return;
    }

    try {
      final result = await _apiService.register(nama, email, password);

      debugPrint('Register result type: ${result.runtimeType}');
      debugPrint('Register result data: $result');

      if (result is Map<String, dynamic>) {
        // Check if registration was successful
        final code = result['code'];
        final status = result['status'];
        final data = result['data'];

        if (code == 201 || code == 200 || status == true) {
          if (!mounted) return;

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrasi berhasil! Silakan login.'),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate back to login
          Navigator.pop(context);
        } else {
          final errorMsg = result['error'] ?? result['message'] ?? 'Registrasi gagal';
          setState(() {
            _showError = true;
            _errorMessage = errorMsg;
          });
        }
      } else {
        debugPrint('Unexpected response format');
        setState(() {
          _showError = true;
          _errorMessage = 'Format response tidak dikenal';
        });
      }
    } catch (e) {
      debugPrint('Exception during registration: $e');
      setState(() {
        _showError = true;
        _errorMessage = 'Gagal terhubung ke server';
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
          // Background image (same as login)
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/libary_login.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.45)),

          // Title (same as login)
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

          // Register Card (same style as login card)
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
                        'Create New Account',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),

                      // Nama
                      TextField(
                        controller: _namaController,
                        decoration: _fieldDecoration('Full Name'),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      // Email
                      TextField(
                        controller: _emailController,
                        decoration: _fieldDecoration('Email'),
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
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
                        onSubmitted: (_) => _onRegister(),
                      ),
                      const SizedBox(height: 16),

                      // Register Button (same style as login button)
                      Row(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD9534F),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            onPressed: _onRegister,
                            child: const Text('Register'),
                          ),
                          const SizedBox(width: 16),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                color: Color(0xFFD81B60),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Error Banner (same style as login)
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
                              const Text(
                                'Error! ',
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

          // Footer (same as login)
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
