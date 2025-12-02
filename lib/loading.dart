import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:enanas/main_screen.dart';
import 'login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LoadingScreen(),
    );
  }
}

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  double progressPercent = 0.0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  void _startLoading() {
    // Reduced duration to 20ms for faster loading (approx 2 seconds total)
    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      setState(() {
        progressPercent += 0.01; // increment by 1%
        if (progressPercent >= 1.0) {
          progressPercent = 1.0;
          _timer.cancel();
          _navigateToNextScreen();
        }
      });
    });
  }

  void _navigateToNextScreen() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive sizes
    double mascotWidth = screenWidth * 0.45;
    double mascotHeight = mascotWidth * (191 / 163); // maintain aspect ratio
    double progressBarWidth = screenWidth * 0.8;
    progressBarWidth = progressBarWidth.clamp(120.0, 320.0);
    double loadingTextSize = screenWidth < 350 ? 18 : 22;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white,
        child: Stack(
          children: [
            // Mascot GIF
            Positioned(
              top: screenHeight * 0.15,
              left: (screenWidth / 2) - (mascotWidth / 2),
              child: Container(
                width: mascotWidth,
                height: mascotHeight,
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF8E86E), Color(0xFFFFD100)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(75),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(75),
                      child: Image.asset(
                        'assets/img/loading.gif',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Progress Bar
            Positioned(
              top: screenHeight * 0.55,
              left: (screenWidth / 2) - (progressBarWidth / 2),
              child: Container(
                width: progressBarWidth,
                height: 13,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8F9),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progressPercent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD100),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),

            // Loading Text
            Positioned(
              top: screenHeight * 0.6,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'Loading',
                    style: TextStyle(
                      fontSize: loadingTextSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progressPercent * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: loadingTextSize,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
