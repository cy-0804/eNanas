import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/announcement_view.dart';
import 'package:enanas/services/firestore_service.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:enanas/farm_setup1.dart';
import 'package:enanas/widgets/time_ago.dart';
import 'package:enanas/harvest_schedule.dart';
import 'dart:io';

// Define the primary brand color
const Color eNanasGreen = Color(0xFF0C512D);
const Color eNanasLightGreen = Color(0xFF67B084);
const Color eNanasGrey = Color(0xFFF7F7F7);
const Color eNanasOrange = Color(0xFFF5B767);

class HomePage extends StatefulWidget {
  final Function(int)? onTabChange;

  const HomePage({super.key, this.onTabChange});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final FarmService _farmService = FarmService();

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
                          ],
                        ),
                      ),

                      // ---------------- BANNER ----------------
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Image.asset(
                          'assets/img/homepagebanner.png',
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.center,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(height: 200, color: Colors.grey),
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
                            GestureDetector(
                              onTap: () {
                                if (widget.onTabChange != null) {
                                  widget.onTabChange!(2); // Switch to Farm tab
                                }
                              },
                              child: _buildSeeAllText(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ---------------- FARM LIST / CAROUSEL ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: StreamBuilder<QuerySnapshot>(
                          stream: _farmService.getFarmsStream(),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            }

                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final farms = snapshot.data?.docs ?? [];

                            if (farms.isEmpty) {
                              // Show "Start Setting Up Your Farm" button if no farms
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const FarmSetup1Page(),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          color: Color(
                                            0xFFE0E0E0,
                                          ), // Light grey background
                                          shape:
                                              BoxShape.circle, // Circle shape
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
                              );
                            }

                            // Show Carousel if farms exist
                            return SizedBox(
                              height: 170,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    farms.length + 1, // +1 for "Add Farm" card
                                itemBuilder: (context, index) {
                                  if (index == farms.length) {
                                    // "Add Farm" Card at the end
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const FarmSetup1Page(),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 120,
                                        margin: const EdgeInsets.only(
                                          right: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF9FAFB),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFE5E7EB),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.add,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                              "Add Farm",
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }

                                  final farm =
                                      farms[index].data()
                                          as Map<String, dynamic>;
                                  final farmName = farm['farmName'] ?? 'Farm';
                                  final location = farm['location'] ?? '';

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              HarvestSchedulePage(
                                                farmId: farms[index].id,
                                                farmName: farmName,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 240,
                                      margin: const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFE5E7EB),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Farm Image / Icon Placeholder
                                          Expanded(
                                            flex: 3,
                                            child: Container(
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFE8F5E9),
                                                borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(11),
                                                  topRight: Radius.circular(11),
                                                ),
                                              ),
                                              child: Center(
                                                child: Icon(
                                                  Icons.spa,
                                                  size: 48,
                                                  color: eNanasGreen
                                                      .withOpacity(0.5),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // Farm Details
                                          Expanded(
                                            flex: 2,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    farmName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF111827),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.location_on,
                                                        size: 12,
                                                        color: Color(
                                                          0xFF6B7280,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          location,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color: Color(
                                                                  0xFF6B7280,
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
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
                            GestureDetector(
                              onTap: () {
                                if (widget.onTabChange != null) {
                                  widget.onTabChange!(
                                    1,
                                  ); // Switch to Announcement tab
                                }
                              },
                              child: _buildSeeAllText(),
                            ),
                          ],
                        ),
                      ),

                      // ---------------- ANNOUNCEMENTS GRID/PLACEHOLDERS ----------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        child: StreamBuilder<QuerySnapshot>(
                          stream: _firestoreService
                              .getRecentAnnouncementsStream(),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            }

                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final docs = snapshot.data?.docs ?? [];
                            final today = DateTime.now();

                            final todaysAnnouncements = docs.where((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final timestamp = data['dateTime'];
                              if (timestamp == null) return false;

                              DateTime date;
                              if (timestamp is Timestamp) {
                                date = timestamp.toDate();
                              } else if (timestamp is String) {
                                date =
                                    DateTime.tryParse(timestamp) ?? DateTime(0);
                              } else {
                                return false;
                              }

                              return date.year == today.year &&
                                  date.month == today.month &&
                                  date.day == today.day;
                            }).toList();

                            if (todaysAnnouncements.isEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(
                                      Icons.event_busy,
                                      size: 48,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      "No announcements today",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF6B7280),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              children: todaysAnnouncements.take(3).map((doc) {
                                final announcement =
                                    doc.data() as Map<String, dynamic>;
                                final String? imagePath = announcement['image'];

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AnnouncementViewPage(
                                              announcement: announcement,
                                              docId: doc.id,
                                            ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                      border: Border.all(
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Image
                                        if (imagePath != null &&
                                            imagePath.isNotEmpty)
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: imagePath.startsWith('http')
                                                ? Image.network(
                                                    imagePath,
                                                    width: 60,
                                                    height: 60,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) => _buildImageError(),
                                                  )
                                                : (imagePath.startsWith(
                                                        'assets',
                                                      )
                                                      ? Image.asset(
                                                          imagePath,
                                                          width: 60,
                                                          height: 60,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (
                                                                context,
                                                                error,
                                                                stackTrace,
                                                              ) =>
                                                                  _buildImageError(),
                                                        )
                                                      : Image.file(
                                                          File(imagePath),
                                                          width: 60,
                                                          height: 60,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (
                                                                context,
                                                                error,
                                                                stackTrace,
                                                              ) =>
                                                                  _buildImageError(),
                                                        )),
                                          )
                                        else
                                          _buildImageError(),
                                        const SizedBox(width: 12),
                                        // Text Content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                announcement['title'] ??
                                                    'No Title',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF0D1814),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                announcement['description'] ??
                                                    '',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF6B7280),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              TimeAgo(
                                                timestamp:
                                                    announcement['dateTime'] ??
                                                    announcement['time'],
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Color(0xFF9CA3AF),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ),

                      const SizedBox(
                        height: 40,
                      ), // Additional padding at the bottom of the scroll view
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.article, color: Color(0xFF9CA3AF)),
    );
  }
}
