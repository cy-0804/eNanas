import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 115),

            // Lorry image
            Image.asset(
              'assets/img/lorry.png',
              width: 281,
              height: 281,
              fit: BoxFit.cover,
            ),

            const SizedBox(height: 40),

            // Log In text
            const Text(
              "Log In",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0D1814),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 25),

            // Username TextField
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Color(0xFFE4E7E6)),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Username",
                    hintStyle: TextStyle(
                      color: Color(0xFF0D1814),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Password TextField
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Color(0xFFE4E7E6)),
                ),
                child: const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Password",
                    hintStyle: TextStyle(
                      color: Color(0xFF0D1814),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // OR text
            const Text(
              "or",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF0D1814),
              ),
            ),

            const SizedBox(height: 20),

            // Apple + Google login buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Apple
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Color(0xFFE4E7E6)),
                    color: Colors.white,
                  ),
                  child: Image.asset('assets/img/apple.png'),
                ),

                const SizedBox(width: 10),

                // Google
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Color(0xFFE4E7E6)),
                    color: Colors.white,
                  ),
                  child: Image.asset('assets/img/google.png'),
                ),
              ],
            ),

            const SizedBox(height: 60),

            // Don't have account?
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: "Don’t have an account?  ",
                    style: TextStyle(
                      color: Color(0xFF0D1814),
                      fontSize: 14,
                    ),
                  ),
                  TextSpan(
                    text: "Sign up",
                    style: const TextStyle(
                      color: Color(0xFF427662),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
