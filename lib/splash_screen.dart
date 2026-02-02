import 'package:flutter/material.dart';
import 'services/session_manager.dart';
import 'login_screen.dart';
import 'main.dart'; // Para acceder a SistemaPOS

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Pequeña demora para que la pantalla de carga no sea un simple parpadeo
    await Future.delayed(const Duration(seconds: 2));

    final sessionManager = SessionManager();
    final bool isLoggedIn = await sessionManager.isLoggedIn();

    if (!mounted) return;

    // Usamos pushReplacement para que el usuario no pueda "volver" a la splash screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => isLoggedIn ? const SistemaPOS() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 100, color: Colors.orange),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Cargando sesión...'),
          ],
        ),
      ),
    );
  }
}
