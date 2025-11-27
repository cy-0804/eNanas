import 'package:enanas/loading.dart';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login.dart';
import 'loading.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LoadingScreen(),
    );
=======
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomePage());
>>>>>>> b51dd942814d2fe38e8a4e52b2b8138b0c08ddf0
  }
}
