import 'package:flutter/material.dart';
import 'package:enanas/widgets/app_bottom_nav.dart';

class AnnouncementPage extends StatefulWidget {
  const AnnouncementPage({super.key});

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  String selectedFilter = 'Popular';
  int selectedNavIndex = 1; // Announcements tab is selected

  // Sample announcement data
  final List<Map<String, dynamic>> announcements = [
    {
      'userName': 'Mdm Murphy',
      'userImage': 'assets/img/user1.png',
      'time': '2 hours ago',
      'title': 'New Kendo CCA in NUS💕💕',
      'image': 'assets/img/announcement1.png',
      'description': 'Guys, I just started a Kendo club in NUS come join.',
      'likes': '5k',
    },
    {
      'userName': 'Leslie Alexander',
      'userImage': 'assets/img/user2.png',
      'time': '8 hours ago',
      'title': 'EUC 2102 Discussion',
      'image': null,
      'description':
          'Just got back from my CCA and reached Hall at 2 am to find out that the project ...... See More',
      'likes': '5k',
    },
    {
      'userName': 'Jamus Lee',
      'userImage': 'assets/img/user3.png',
      'time': '4 hours ago',
      'title': 'Ayam penyet interest group',
      'image': 'assets/img/announcement3.png',
      'description': 'Penyet in NUS COM3 is da bomb. ...... See More',
      'likes': '5k',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Announcement',
          style: TextStyle(
            color: Color(0xFF0D1814),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF0D1814)),
            onPressed: () {
              // Handle menu action
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sort filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text(
                  'Sort:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0D1814),
                  ),
                ),
                const SizedBox(width: 12),
                _buildFilterButton('Popular'),
                const SizedBox(width: 8),
                _buildFilterButton('Recent'),
                const SizedBox(width: 8),
                _buildFilterButton('Trending'),
              ],
            ),
          ),
          
          // Announcements list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: announcements.length,
              itemBuilder: (context, index) {
                return _buildAnnouncementCard(announcements[index]);
              },
            ),
          ),
        ],
      ),
      
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Handle add announcement
        },
        backgroundColor: const Color(0xFFFDB300),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 32,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      
      // Bottom Navigation Bar
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }

  // Filter button widget
  Widget _buildFilterButton(String text) {
    final bool isSelected = selectedFilter == text;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = text;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF40B4E5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF40B4E5) : const Color(0xFF40B4E5),
            width: 1,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF40B4E5),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Announcement card widget
  Widget _buildAnnouncementCard(Map<String, dynamic> announcement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info header
          Row(
            children: [
              // User avatar
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFE5E7EB),
                backgroundImage: announcement['userImage'] != null
                    ? AssetImage(announcement['userImage'])
                    : null,
                child: announcement['userImage'] == null
                    ? const Icon(Icons.person, color: Color(0xFF9CA3AF))
                    : null,
              ),
              const SizedBox(width: 12),
              
              // User name and time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement['userName'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D1814),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      announcement['time'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              
              // More options button
              IconButton(
                icon: const Icon(Icons.more_vert, size: 20),
                color: const Color(0xFF9CA3AF),
                onPressed: () {
                  // Handle more options
                },
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Title
          Text(
            announcement['title'],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D1814),
            ),
          ),
          
          // Image if exists
          if (announcement['image'] != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                announcement['image'],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 200,
                    color: const Color(0xFFF3F4F6),
                    child: const Icon(
                      Icons.image,
                      size: 48,
                      color: Color(0xFF9CA3AF),
                    ),
                  );
                },
              ),
            ),
          ],
          
          const SizedBox(height: 12),
          
          // Action buttons (like and share)
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  // Handle like
                },
                child: Row(
                  children: [
                    const Icon(Icons.favorite_border, size: 20, color: Color(0xFF6B7280)),
                    const SizedBox(width: 4),
                    Text(
                      announcement['likes'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: () {
                  // Handle share
                },
                child: const Icon(Icons.share_outlined, size: 20, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Description
          Text(
            announcement['description'],
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF374151),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
