import 'package:enanas/loading.dart';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login.dart';
import 'loading.dart';
import 'profile.dart';
import 'registration.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const EntrepreneurRegistrationPage(),
    );
  }
}
