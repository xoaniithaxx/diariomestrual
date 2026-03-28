import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/welcome_config_provider.dart';
import 'modo_bloqueo_screen.dart';

/// 🌸 BaseScreen que usa el color, modo oscuro y estilos personalizados
class BaseScreen extends StatelessWidget {
  final Widget child;
  final String title;

  const BaseScreen({
    super.key,
    required this.child,
    this.title = '',
  });

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<WelcomeConfigProvider>(context);

    final isDark = config.darkMode;
    final primary = config.primaryColor;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: primary,
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: child,

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const ModoBloqueoScreen(),
            ),
          );
        },
        backgroundColor: Colors.redAccent,
        child: const Icon(Icons.warning, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

