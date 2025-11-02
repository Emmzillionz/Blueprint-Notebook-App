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
          builder: (context) => const NavMainScreen(),
        ),
      );
    } else {
      setState(() {
        isloading = false;
      });
      showSnackBAR(context, "Login Failed $result");
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQueryData = MediaQuery.of(context);
    final screenHeight = mediaQueryData.size.height;
    final screenWidth = mediaQueryData.size.width;
    return Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Image
                Image.asset(
                  "assets/images/loginn.png",
                  fit: BoxFit.fill,
                  height: 300,
                  width: screenWidth * 1.0,
                ),

                //Welcome Text
                Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: Text("Welcome back!",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 30,
                          color: const Color(0xFF000000))),
                ),

                // Subtext
                Text("Enter the details below to sign in.",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF000000))),

                // Email TextField
                Padding(
                  padding: const EdgeInsets.only(
                    top: 36,
                    left: 22,
                    right: 22,
                  ),
                  child: TextField(
                    cursorColor: Colors.blueAccent,
                    controller: emailController,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          color: const Color(0xFF000000),
                        ),
                    decoration: InputDecoration(
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.blueAccent,
                        ),
                      ),
                      hintText: 'Email',
                      hintStyle:
                          Theme.of(context).textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: const Color(0xFF9E9EA4),
                              ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFF000000),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Password TextField
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: TextField(
                    cursorColor: Colors.blueAccent,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          color: const Color(0xFF000000),
                        ),
                    controller: passwordController,
                    decoration: InputDecoration(
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.blueAccent,
                        ),
                      ),
                      hintText: 'Password',
                      hintStyle:
                          Theme.of(context).textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: const Color(0xFF9E9EA4),
                              ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFFD8D8DB),
                        ),
                      ),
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
                          color: const Color(0xFFD8D8DB),
                        ),
                      ),
                    ),
                    obscureText: isPasswordHidden,
                  ),
                ),

                const SizedBox(height: 25),

                // Elevated Button
                isloading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.blueAccent,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: const ButtonStyle(
                                  backgroundColor: MaterialStatePropertyAll(
                                      Colors.blueAccent)),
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

                const SizedBox(
                  height: 20,
                ),

                // Don't have an Account Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Dont't have an account?",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            color: Colors.black),
                      ),

                      const SizedBox(width: 5),

                      // Signup Text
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
                ),
              ],
            )));
  }
}
