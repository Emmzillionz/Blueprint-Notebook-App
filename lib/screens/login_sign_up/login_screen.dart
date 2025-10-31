import 'package:flutter/material.dart';
import 'package:gemini_provider/home_page.dart';
import 'package:gemini_provider/screens/login_sign_up/sign_up_screen.dart';
import 'package:gemini_provider/screens/nav_mainscreen/nav_main_screen.dart';

import '../../Widgets/snackbar.dart';
import '../../service/auth_service.dart';
import '../nav_mainscreen/home_note.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isloading = false;
  bool isPasswordHidden = true;
  final AuthService _authService = AuthService();

  // signup function to handle user registration
  void _login() async {
    setState(() {
      isloading = true;
    });
    // call the method
    final result = await _authService.loginUser(
      email: emailController.text,
      password: passwordController.text,
    );
    if (result == 'success') {
      setState(() {
        isloading = false;
      });
      // navigate to the next screen with escape
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>  const NavMainScreen(),
        ),
      );
    } else {
      setState(() {
        isloading = false;
      });
      showSnackBAR(context, "Signup Failed $result");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          bottom: 30,
        ),
        child: Column(
          children: [
            Image.asset(
              "assets/images/login1.png",
              fit: BoxFit.fitWidth,
              height: 300,
              width: double.maxFinite,
            ),
            const SizedBox(
              height: 25,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(),
                  focusColor: Colors.grey,
                ),
              ),
            ),
            const SizedBox(
              height: 25,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                controller: passwordController,
                decoration: InputDecoration(
                  hoverColor: Colors.grey,
                  labelText: 'PASSWORD',
                  focusedBorder: const OutlineInputBorder(),
                  focusColor: Colors.grey,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                obscureText: isPasswordHidden,
              ),
            ),
            const SizedBox(
              height: 25,
            ),
            isloading
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: const ButtonStyle(
                              backgroundColor:
                                  MaterialStatePropertyAll(Colors.blueAccent)),
                          onPressed: () {
                            _login();
                          },
                          child: const Text('Login',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              )),
                        )),
                  ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text("Dont't have an account?"),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignUpScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Signup here",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
