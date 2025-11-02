import 'package:flutter/material.dart';
import 'package:gemini_provider/Widgets/snackbar.dart';
import 'package:gemini_provider/screens/login_sign_up/login_screen.dart';
import 'package:gemini_provider/screens/nav_mainscreen/nav_main_screen.dart';
import 'package:gemini_provider/service/auth_service.dart';
import '../nav_mainscreen/home_note.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isloading = false;
  bool isPasswordHidden = true;
  final AuthService _authService = AuthService();

  // signup function to handle user registration
  void _signup() async {
    setState(() {
      isloading = true;
    });
    // call the method
    final result = await _authService.signUpUser(
      email: emailController.text,
      password: passwordController.text,
      name: nameController.text,
    );
    if (result == 'success') {
      setState(() {
        isloading = false;
      });
      // navigate to the next screen with escape
      showSnackBAR(context, "Signup successful! Now Turn to Login");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const NavMainScreen(),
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
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              height: 360,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 17),

              // Create Account Image
              child: Stack(
                children: [
                  // Create Account Text
                  Positioned(
                    child: Align(
                      alignment: const Alignment(-0.07, 0.73),
                      child: Text(
                        'Create account',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 30,
                                  color: const Color(0xFF000000),
                                ),
                      ),
                    ),
                  ),

                  // Login Image
                  Image.asset(
                    "assets/images/signup1.png",
                    fit: BoxFit.fill,
                    height: 300,
                    width: double.infinity,
                  ),

                  // Enter details Text
                  Align(
                    alignment: const Alignment(0, 0.88),
                    child: Text("Enter the details below to sign up.",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF000000))),
                  )
                ],
              ),
            ),

            // Name TextField
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                cursorColor: Colors.blueAccent,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: const Color(0xFF000000),
                ),
                controller: nameController,
                decoration: InputDecoration(
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blueAccent,
                    ),
                  ),
                  hintText: 'Full name',
                  hintStyle: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: const Color(0xFF9E9EA4),
                      fontSize: 16,
                      fontWeight: FontWeight.w400),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFD8D8DB))),
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // Email TextField
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                cursorColor: Colors.blueAccent,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: const Color(0xFF000000),
                ),
                controller: emailController,
                decoration: InputDecoration(
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blueAccent,
                    ),
                  ),
                  hintText: 'Email',
                  hintStyle: Theme.of(context).textTheme.displaySmall?.copyWith(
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
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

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
                  hintStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF9E9EA4)),
                  hintText: 'Password',
                  border: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Color(0xFFD8D8DB),
                      ),
                      borderRadius: BorderRadius.circular(8)),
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
                      color: const Color(0xFF000000),
                    ),
                  ),
                ),
                obscureText: isPasswordHidden,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // Elevated Button
            isloading
                ? const Center(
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
                            _signup();
                          },
                          child: const Text('Signup',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              )),
                        )),
                  ),

            const SizedBox(
              height: 15,
            ),

            // Already have an Account Text and Login TextButton
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Already have an account?",
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: const Color(0xFF555555),
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                        ),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Login here",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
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
