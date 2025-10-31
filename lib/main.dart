// lib/main.dart


import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gemini_provider/firebase_options.dart';
import 'package:gemini_provider/provider/theme_provider.dart';
import 'package:gemini_provider/screens/account/account_screen.dart';
import 'package:gemini_provider/screens/edit_note_sreen.dart';
import 'package:gemini_provider/screens/login_sign_up/login_screen.dart';
import 'package:gemini_provider/screens/nav_mainscreen/home_note.dart';
// ... other imports ...
import 'package:gemini_provider/screens/nav_mainscreen/nav_main_screen.dart';
import 'package:gemini_provider/service/auth_gate.dart';
import 'package:google_fonts/google_fonts.dart';
// Hive imports (hive, hive_flutter, path_provider) are removed
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/cart_model.dart';
import 'models/note_model.dart';
import 'provider/note_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('✅ Firebase initialized successfully.');

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;
  final initialTheme = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => NoteProvider()..init()),
      ChangeNotifierProvider(create: (_) => ThemeProvider(initialTheme),
      ),
    ],
    child: const MyApp(),
  ),);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, });

  @override
  State<MyApp> createState() => _MyAppState();

}

class _MyAppState extends State<MyApp> {

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      title: 'Firebase Fetch Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(hoverColor: const Color(0xFFF5F5F5),
        useMaterial3: true,
        brightness: Brightness.light, // 👈 custom font
      ),
      darkTheme: ThemeData(brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1F1F1F),
        cardTheme: const CardTheme(color: Colors.black26),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F1F1F),
        ), hoverColor: Colors.black26,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
        fontFamily: 'Poppins',
      ),
      themeMode: themeProvider.themeMode,
      home:const AuthGate(),
    );
  }
}