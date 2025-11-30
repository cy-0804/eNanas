import 'package:flutter/material.dart';
import 'package:enanas/home_page.dart';
import 'package:enanas/annoucement.dart';
import 'package:enanas/profile.dart';

// Define the colors
const Color eNanasGreen = Color(0xFF0C512D);
const Color eNanasLightGreen = Color(0xFF67B084);

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black12, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _BottomNavItem(
                  assetPath: 'assets/img/home.png',
                  label: "Home",
                  active: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  assetPath: 'assets/img/announcement.png',
                  label: "Announce",
                  active: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  assetPath: 'assets/img/farm.png',
                  label: "Farm",
                  active: currentIndex == 2,
                  onTap: () => onTap(2),
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  icon: Icons.settings,
                  label: "Settings",
                  active: currentIndex == 3,
                  onTap: () => onTap(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String? assetPath;
  final IconData? icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _BottomNavItem({
    this.assetPath,
    this.icon,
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
              )
            else if (icon != null)
              Icon(
                icon,
                size: 22,
                color: active ? eNanasLightGreen : const Color(0xFF676767),
              ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
