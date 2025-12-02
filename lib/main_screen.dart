import 'package:flutter/material.dart';
import 'package:enanas/home_page.dart';
import 'package:enanas/annoucement.dart';
import 'package:enanas/settings.dart';
import 'package:enanas/widgets/app_bottom_nav.dart';
import 'package:enanas/farm_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onTabChange: _onTabTapped),
      const AnnouncementPage(),
      const FarmPage(),
      const SettingsPage(),
    ];
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
