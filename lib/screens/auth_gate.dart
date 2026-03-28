import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Importamos las pantallas de destino
import 'package:diariomestrual/diario_intimo_screen.dart'; // Tu pantalla principal
// 🚀 NUEVA IMPORTACIÓN: Necesaria para la salida no autenticada
import 'welcome_screen.dart'; 

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder escucha el estado de autenticación de Firebase
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      
      builder: (context, snapshot) {
        // 1. Mostrar pantalla de carga mientras se verifica el estado (waiting).
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Colors.pink),
            ),
          );
        }

        // 2. Si el usuario SÍ está logueado (hasData es verdadero y hay un User),
        //    mostramos la pantalla principal (Diario).
        if (snapshot.hasData && snapshot.data != null) {
          return const DiarioIntimoScreen();
        } 
        
        // 3. Cualquier otra situación (NO logueado)
        // 🚀 CORRECCIÓN: Si no hay nadie logueado, vamos a la Pantalla de Bienvenida.
        return WelcomeScreen(); 
      },
    );
  }
}
