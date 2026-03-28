import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/welcome_config_provider.dart';
import 'configuracion_bienvenida_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _tapCount = 0;
  DateTime? _lastTapTime;

  void _handleSecretTap(BuildContext context) {
    final now = DateTime.now();

    // Reinicia contador si pasó mucho tiempo entre toques
    if (_lastTapTime == null ||
        now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
      _tapCount = 0;
    }

    _lastTapTime = now;
    _tapCount++;

    if (_tapCount >= 5) {
      _tapCount = 0;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ConfiguracionBienvenidaScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WelcomeConfigProvider>(context);

    final backgroundColor =
        provider.darkMode ? Colors.grey.shade900 : Colors.white;
    final textColor = provider.darkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: provider.primaryColor,
        title: Text(
          provider.appTitle,
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono con acceso oculto
            GestureDetector(
              onTap: () => _handleSecretTap(context),
              child: Icon(
                provider.iconData,
                size: 100,
                color: provider.primaryColor,
              ),
            ),

            const SizedBox(height: 20),

            // 🔐 Subtítulo fijo seguro
            Text(
              'Bienvenida/o',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 10),

            // 🔐 Mensaje secundario fijo seguro
            Text(
              'Esta es tu app de confianza',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: textColor.withOpacity(0.7),
              ),
            ),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: provider.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.favorite, color: Colors.white),
              label: const Text(
                'Entrar',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}


