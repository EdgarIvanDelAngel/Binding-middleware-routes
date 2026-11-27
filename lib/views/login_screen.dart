import 'package:flutter/material.dart';

import '../providers/app_providers.dart';
import 'student_list_screen.dart';

// ---------------------------------------------------------
// 1. PANTALLA DE LOGIN SIMULADO
// ---------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'profesor@colegio.com');
  final _passwordController = TextEditingController(text: '123456');

  Future<void> _handleLogin() async {
    final loginController = AppProviders.loginControllerOf(context);

    final success = await loginController.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (!success) {
      final errorMessage = loginController.errorMessage ??
          'Por favor, ingresa correo y contraseña';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final sessionEmail =
        loginController.session?.email ?? _emailController.text.trim();

    // Navegación a la lista de estudiantes pasando datos por constructor
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentListScreen(teacherEmail: sessionEmail),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginController = AppProviders.loginControllerOf(context);

    return ListenableBuilder(
      listenable: loginController,
      builder: (context, _) {
        final isLoading = loginController.isLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Ingreso al Sistema'),
            centerTitle: true,
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school, size: 72, color: Colors.indigo),
                    const SizedBox(height: 16),
                    const Text(
                      'Portal Docente',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 24),
                    isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: _handleLogin,
                              child: const Text('Iniciar Sesión'),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
