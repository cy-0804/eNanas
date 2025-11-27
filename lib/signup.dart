import 'package:flutter/material.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    // -- Colors from CSS --
    const Color textMain = Color(0xFF0D1814);
    const Color borderColor = Color(0xFFE4E7E6);
    const Color btnGradientTop = Color(0xFFA0BAB0); 
    const Color btnGradientBottom = Color(0xFF427662); 
    const Color linkColor = Color(0xFF427662);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                
// --- Header Section ---
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // 1. Content (Image + Text)
                    Padding(
                      // Adjust 'top' to push the whole block down if it hits the arrow
                      padding: const EdgeInsets.only(top: 10.0), 
                      child: Column(
                        children: [
                          const SizedBox(height: 90),
                          // --- NEW MAIN IMAGE ---
                          Container(
                            width: 150, // Adjust size as needed
                            height: 150,
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              image: const DecorationImage(
                                image: AssetImage('assets/img/signupmain.png'), // Replace with your signup image
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          
                          // Welcome Text
                          const Text(
                            "Welcome to eNanas",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0D1814), // textMain
                              fontFamily: 'DM Sans', 
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Create an account to access.",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF0D1814), // textMain
                              fontFamily: 'DM Sans',
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. Back Arrow (Placed last so it floats ON TOP)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context); 
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.arrow_back, color: Color(0xFF0D1814)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // --- Form Section ---
                _buildTextField("Username"),
                const SizedBox(height: 12),
                _buildTextField("Email Address", keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _buildTextField("Password (8+ Characters)", isPassword: true),

                const SizedBox(height: 24),

                // --- Sign Up Button (Gradient) ---
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [btnGradientTop, btnGradientBottom],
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
                        // Handle Sign Up Logic
                      },
                      child: const Center(
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // --- Alternative / OR ---
                const Text(
                  "or",
                  style: TextStyle(
                    fontSize: 14,
                    color: textMain,
                  ),
                ),

                const SizedBox(height: 12),

                // --- Social Buttons ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialBtn('assets/img/apple.png', borderColor),
                    const SizedBox(width: 16),
                    _buildSocialBtn('assets/img/google.png', borderColor),
                  ],
                ),

                const SizedBox(height: 40),

                // --- Footer / Login Link ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? ",
                      style: TextStyle(
                        fontSize: 14,
                        color: textMain,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context); // Go back to Login
                      },
                      child: const Text(
                        "Log In",
                        style: TextStyle(
                          fontSize: 14,
                          color: linkColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper Widget for Text Fields ---
  Widget _buildTextField(String placeholder,
      {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE4E7E6)),
      ),
      child: TextField(
        obscureText: isPassword,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF0D1814),
        ),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: const TextStyle(
            color: Color(0xFF0D1814),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          isDense: true,
        ),
      ),
    );
  }

  // --- Helper Widget for Social Buttons ---
  Widget _buildSocialBtn(String assetPath, Color borderColor) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}