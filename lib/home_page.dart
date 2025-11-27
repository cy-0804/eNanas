import 'package:flutter/material.dart';

// Define the primary brand color
const Color eNanasGreen = Color(0xFF0C512D);
const Color eNanasLightGreen = Color(0xFF67B084);
const Color eNanasGrey = Color(0xFFF7F7F7);
const Color eNanasOrange = Color(0xFFF5B767);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Reusable widget for the 'See All' link
  Widget _buildSeeAllText() {
    return const Text(
      "See All",
      style: TextStyle(
        color: eNanasOrange, // Used for the link color
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }

  // Reusable widget for the section title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          // Fix design at Figma width (390)
          width: screenWidth > 390 ? 390 : screenWidth,
          color: Colors.white,
          child: Column(
            children: [
              // ---------------- MAIN SCROLLABLE CONTENT ----------------
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ---------------- APP BAR ----------------
                      Padding(
                        // Reduced top padding since the design shows it close to the status bar
                        padding: const EdgeInsets.only(
                          top: 50,
                          left: 16,
                          right: 16,
                          bottom: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              "eNanas",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight
                                    .w700, // Slightly bolder for 'eNanas'
                                color: eNanasGreen,
                              ),
                            ),
                            Icon(
                              Icons.more_vert,
                              size: 28,
                              color: Color(0xFF5A5A5A),
                            ), // Adjusted icon color
                          ],
                        ),
                      ),

                      // ---------------- SEARCH BAR ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: eNanasGrey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: Color(0xFF909090),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    isCollapsed: true,
                                    border: InputBorder.none,
                                    hintText: "Search",
                                    hintStyle: TextStyle(
                                      color: Color(0xFF909090),
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ---------------- BANNER ----------------
                      Container(
                        height: 160, // Parent container sets the height
                        margin: const EdgeInsets.symmetric(horizontal: 40),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Image.asset(
                          'assets/img/homepagebanner.png',
                          fit: BoxFit.cover,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ---------------- MY FARMS TITLE ROW ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSectionTitle("My Farms"),
                            _buildSeeAllText(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ---------------- ADD FARM (PLACEHOLDER FOR FARM LIST) ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Color(
                                        0xFFE0E0E0,
                                      ), // Light grey background
                                      shape: BoxShape.circle, // Circle shape
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.add,
                                        size: 24,
                                        color: Color(
                                          0xFF505050,
                                        ), // Dark grey icon
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Start Setting Up Your Farm",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ---------------- ANNOUNCEMENTS TITLE ROW ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSectionTitle("Today's Announcements"),
                            _buildSeeAllText(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ---------------- ANNOUNCEMENTS GRID/PLACEHOLDERS ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        child: Column(
                          children: List.generate(
                            2,
                            (index) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: 12,
                              ), // spacing between boxes
                              child: Container(
                                width: double.infinity, // full width
                                height: 100, // adjust height as needed
                                decoration: BoxDecoration(
                                  color: eNanasGrey,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 40,
                      ), // Additional padding at the bottom of the scroll view
                    ],
                  ),
                ),
              ),

              // ---------------- BOTTOM NAV ----------------
              Container(
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.black12, width: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    BottomNavItem(
                      assetPath: 'assets/img/home.png',
                      label: "Home",
                      active: true,
                    ),
                    BottomNavItem(
                      assetPath: 'assets/img/announcement.png',
                      label: "Announcements",
                    ),
                    BottomNavItem(
                      assetPath: 'assets/img/farm.png',
                      label: "Farm",
                    ),
                    BottomNavItem(
                      assetPath: 'assets/img/profile.png',
                      label: "Profile",
                    ),
                  ],
                ),
              ),

              // ---------------- HOME INDICATOR ----------------
              Container(
                height: 10, // Combined space for indicator and bottom safety
                alignment: Alignment.center,
                child: Container(
                  width: 134, // Standard iOS home indicator width is around 134
                  height: 5,
                  decoration: BoxDecoration(
                    color:
                        Colors.black, // Home indicator is black in the design
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(
                height: 8,
              ), // Padding below the home indicator if needed, but often handled by safe area
            ],
          ),
        ),
      ),
    );
  }
}

class BottomNavItem extends StatelessWidget {
  final IconData? icon; // Optional
  final String? assetPath; // Optional
  final String label;
  final bool active;

  const BottomNavItem({
    super.key,
    this.icon,
    this.assetPath,
    required this.label,
    this.active = false,
  }) : assert(
         icon != null || assetPath != null,
         'Either icon or assetPath must be provided',
       );

  @override
  Widget build(BuildContext context) {
    Widget displayedIcon;

    if (assetPath != null) {
      displayedIcon = Image.asset(
        assetPath!,
        width: 22,
        height: 22,
        color: active ? eNanasLightGreen : const Color(0xFF676767),
      );
    } else {
      displayedIcon = Icon(
        icon,
        color: active ? eNanasLightGreen : const Color(0xFF676767),
        size: 22,
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        displayedIcon,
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
    );
  }
}
