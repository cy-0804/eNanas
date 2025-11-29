import 'package:flutter/material.dart';
import 'package:enanas/home_page.dart';
import 'package:enanas/annoucement.dart';
import 'package:enanas/profile.dart';

// Define the colors
const Color eNanasGreen = Color(0xFF0C512D);
const Color eNanasLightGreen = Color(0xFF67B084);

class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.black12, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavItem(
            assetPath: 'assets/img/home.png',
            label: "Home",
            active: currentIndex == 0,
            onTap: () {
              if (currentIndex != 0) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              }
            },
          ),
          _BottomNavItem(
            assetPath: 'assets/img/announcement.png',
            label: "Announcements",
            active: currentIndex == 1,
            onTap: () {
              if (currentIndex != 1) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AnnouncementPage()),
                );
              }
            },
          ),
          _BottomNavItem(
            assetPath: 'assets/img/farm.png',
            label: "Farm",
            active: currentIndex == 2,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Farm page coming soon!')),
              );
            },
          ),
          _BottomNavItem(
            assetPath: 'assets/img/profile.png',
            label: "Profile",
            active: currentIndex == 3,
            onTap: () {
              if (currentIndex != 3) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String? assetPath;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _BottomNavItem({
    this.assetPath,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (assetPath != null)
              Image.asset(
                assetPath!,
                width: 22,
                height: 22,
                color: active ? eNanasLightGreen : const Color(0xFF676767),
              ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? eNanasLightGreen : const Color(0xFF676767),
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
