import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:enanas/signup.dart'; 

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
                  border: Border.all(color: const Color(0xFFE4E7E6)),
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
                  border: Border.all(color: const Color(0xFFE4E7E6)),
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

            // --- LOGIN BUTTON  ---
            Container(
              width: 205,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFA0BAAF),
                    Color(0xFF426F62),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D1814).withOpacity(0.15),
                    offset: const Offset(0, 2),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    // Handle Login Action
                  },
                  child: const Center(
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.17,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // OR text
            const Text(
              "or",
              style: TextStyle(fontSize: 14, color: Color(0xFF0D1814)),
            ),

            const SizedBox(height: 20),

            // Apple + Google login buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialBtn(
                  'assets/img/apple.png',
                  () {
                    // Handle Apple Tap
                    print("Apple Tapped"); 
                  },
                ),
                const SizedBox(width: 10),
                _buildSocialBtn(
                  'assets/img/google.png',
                  () {
                    // Handle Google Tap
                    print("Google Tapped");
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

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
                    // Add the recognizer here
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpPage(),
                          ),
                        );
                      },
                  ),
                ],
              ),
            ),
          const SizedBox(height: 60),
             
          ],
        ),
      ),
    );
  }

// Helper function for Social Buttons with Click Effect
  Widget _buildSocialBtn(String assetPath, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFE4E7E6)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(12),
          child: Image.asset(
            assetPath,
            // Ensure the image doesn't block the click hit-test
            fit: BoxFit.contain, 
          ),
        ),
      ),
    );
  }
  
}