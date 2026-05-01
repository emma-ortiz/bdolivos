import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/admin_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const OlivosVerdesApp());
}

class OlivosVerdesApp extends StatelessWidget {
  const OlivosVerdesApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definimos los colores base una vez
    const colorPrimarioVerde = Color(0xFF6B8E23); // Verde Olivo
    const colorSecundarioRosa = Color(0xFFF48FB1); // Rosa Suave
    const colorFondoClaro = Color(0xFFF1F8E9); // Verde muy claro para fondo

    return MaterialApp(
      title: 'Olivos Verdes Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Configuración global de la paleta de colores
        colorScheme: ColorScheme.fromSeed(
          seedColor: colorPrimarioVerde,
          primary: const Color(0xFF556B2F), // Verde oscuro para textos
          secondary: colorSecundarioRosa,
          surface: colorFondoClaro,
        ),
        scaffoldBackgroundColor: colorFondoClaro,

        // Estilo global para Tarjetas (Cards)
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 3,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        ),

        // Estilo global para Diálogos (Popups)
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          titleTextStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Color(0xFF556B2F),
          ),
        ),

        // Estilo global para Campos de Texto (Input)
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
          labelStyle: const TextStyle(color: Color(0xFF556B2F)),
        ),

        // Estilo global para Botones Principales
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorSecundarioRosa,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) return const AdminScreen();
          return const LoginScreen();
        },
      ),
    );
  }
}
