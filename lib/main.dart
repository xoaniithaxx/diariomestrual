import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Pantallas principales
import 'package:diariomestrual/diario_intimo_screen.dart';
import 'package:diariomestrual/modo_bloqueo_screen.dart';
import 'package:diariomestrual/base_screen.dart';

// Pantallas de autenticación
import 'package:diariomestrual/screens/welcome_screen.dart';
import 'package:diariomestrual/screens/login_screen.dart';
import 'package:diariomestrual/screens/signup_screen.dart';
import 'package:diariomestrual/screens/auth_gate.dart';

// Proveedores
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/welcome_config_provider.dart';

// Pantalla configuración
import 'package:diariomestrual/screens/configuracion_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Error al inicializar Firebase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => WelcomeConfigProvider()),
      ],
      child: Consumer2<ThemeProvider, WelcomeConfigProvider>(
        builder: (context, themeProvider, welcomeConfig, _) {
          final isDark = welcomeConfig.darkMode;
          final color = welcomeConfig.primaryColor;

          return MaterialApp(
            debugShowCheckedModeBanner: false,

            // 📝 Título dinámico
            title: welcomeConfig.appTitle.isNotEmpty
                ? welcomeConfig.appTitle
                : 'Diario Menstrual',

            // 🎨 TEMA DINÁMICO A TODA LA APP
            theme: ThemeData(
              useMaterial3: true,
              brightness: isDark ? Brightness.dark : Brightness.light,
              primaryColor: color,

              // 🔥 CLAVE PARA QUE TODAS LAS PANTALLAS CAMBIEN
              colorScheme: ColorScheme.fromSeed(
                seedColor: color,
                brightness: isDark ? Brightness.dark : Brightness.light,
              ),

              // 🔥 AppBar dinámico
              appBarTheme: AppBarTheme(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
              ),

              // 🔥 Botones dinámicos
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // Rutas
            initialRoute: '/',
            routes: {
              '/': (context) => const AuthGate(),

              // Autenticación
              '/login': (context) => const LoginScreen(),
              '/registro': (context) => const SignupScreen(),

              // Flujo principal
              '/welcome': (context) => const WelcomeScreen(),
              '/diario': (context) => const DiarioIntimoScreen(),
              '/modoBloqueo': (context) => const ModoBloqueoScreen(),

              // Configuración
              '/configuracion': (context) => const ConfiguracionScreen(),
            },
          );
        },
      ),
    );
  }
}

