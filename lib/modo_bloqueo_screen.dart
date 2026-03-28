import 'package:flutter/material.dart';

class ModoBloqueoScreen extends StatelessWidget {
  const ModoBloqueoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 120,
                ),
                SizedBox(height: 20),
                Text(
                  'Teléfono bloqueado',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Presiona el botón para salir del modo seguro',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),

          // 🔓 Botón para salir del modo bloqueo
          Positioned(
            bottom: 60,
            right: 30,
            left: 30,
            child: ElevatedButton.icon(
              onPressed: () {
                // 🚀 Navega directo al WelcomeScreen y limpia la pila de pantallas
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/welcome', // Ruta de destino
                  (Route<dynamic> route) => false, // Elimina todo el stack previo
                );
              },
              icon: const Icon(Icons.lock_open, color: Colors.white),
              label: const Text(
                'Salir del modo bloqueo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
