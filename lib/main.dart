// lib/main.dart


import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gemini_provider/firebase_options.dart';
import 'package:gemini_provider/screens/edit_note_sreen.dart';
import 'package:gemini_provider/screens/login_sign_up/login_screen.dart';
import 'package:gemini_provider/screens/nav_mainscreen/home_note.dart';
// ... other imports ...
import 'package:gemini_provider/screens/nav_mainscreen/nav_main_screen.dart';
import 'package:google_fonts/google_fonts.dart';
// Hive imports (hive, hive_flutter, path_provider) are removed
import 'package:provider/provider.dart';

import 'models/cart_model.dart';
import 'models/note_model.dart';
import 'models/note_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('✅ Firebase initialized successfully.');
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => NoteProvider()..init()),
    ],
    child: const MyApp(),
  ),);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Fetch Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: GoogleFonts.lato().fontFamily,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
          }

          if (snapshot.hasData) {
            return MultiProvider(
              providers: [
                ChangeNotifierProvider(
                  // We still call init() to start the Firestore stream
                  create: (_) => NoteProvider()..init(),
                ),
                ChangeNotifierProvider(
                  create: (_) => CartModel(),
                ),

              ],
              child:  const NavMainScreen(),
            );
          } return const LoginScreen();
        },
      ),
    );
  }
}