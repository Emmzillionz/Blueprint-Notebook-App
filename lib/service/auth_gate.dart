import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gemini_provider/screens/nav_mainscreen/nav_main_screen.dart';
import 'package:provider/provider.dart';

import '../models/cart_model.dart';
import '../provider/note_provider.dart';
import '../provider/theme_provider.dart';
import '../screens/login_sign_up/login_screen.dart';
import '../screens/login_sign_up/sign_up_screen.dart';

class AuthGate extends StatefulWidget {

  const AuthGate({
    super.key,

  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    Provider.of<ThemeProvider>(context);
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => NoteProvider()..init()),
              ChangeNotifierProvider(create: (_) => CartModel()),
            ],
            child:  const NavMainScreen(),
          );
        }
        return const LoginScreen();
      },
    );
  }
}
