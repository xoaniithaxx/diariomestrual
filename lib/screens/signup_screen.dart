import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart'; // Necesario para acceder al provider

// Providers
import '../providers/welcome_config_provider.dart'; // Importamos el provider

// Pantallas
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void _signup() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos son obligatorios.')),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden.')),
      );
      return;
    }

    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Registro exitoso! Por favor, inicia sesión.')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Error al registrar. Inténtalo de nuevo.';

      if (e.code == 'weak-password') {
        errorMessage = 'La contraseña es muy débil. Debe tener al menos 6 caracteres.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Ya existe una cuenta con este correo electrónico.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'El formato del correo electrónico no es válido.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 💡 1. Obtener la configuración de color y tema
    final welcomeConfig = Provider.of<WelcomeConfigProvider>(context);
    final primary = welcomeConfig.primaryColor;
    final isDark = welcomeConfig.darkMode;

    return Scaffold(
      // 💡 Aplicar modo oscuro/claro al fondo
      backgroundColor: isDark ? Colors.black : Colors.white, 
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        // 💡 Aplicar color primario al AppBar
        backgroundColor: primary, 
        foregroundColor: Colors.white, // Color del texto del título y flecha
        // ✅ Flecha de retroceso hacia la pantalla de Login
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white), // Color blanco para la flecha
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ),
            );
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Regístrate para continuar',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  // 💡 Aplicar color primario al texto
                  color: primary, 
                ),
              ),
              const SizedBox(height: 40),

              // Campo de Email (Manteniendo el estilo por defecto de Flutter)
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Correo Electrónico',
                  prefixIcon: Icon(Icons.email, color: primary),
                  border: const OutlineInputBorder(),
                  labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black),
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  filled: isDark,
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 20),

              // Campo de Contraseña
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.lock, color: primary),
                  border: const OutlineInputBorder(),
                  labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black),
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  filled: isDark,
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 20),

              // Campo de Confirmar Contraseña
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirmar Contraseña',
                  prefixIcon: Icon(Icons.lock_reset, color: primary),
                  border: const OutlineInputBorder(),
                  labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black),
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  filled: isDark,
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 40),

              // Botón de Registro
              ElevatedButton(
                onPressed: _signup,
                style: ElevatedButton.styleFrom(
                  // 💡 Aplicar color primario al botón
                  backgroundColor: primary, 
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('REGISTRARSE', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 20),

              // Enlace a la Pantalla de Login
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                // 💡 Aplicar color primario al enlace
                child: Text('¿Ya tienes cuenta? Inicia sesión', style: TextStyle(color: primary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}