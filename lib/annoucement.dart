import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/announcement_upload.dart';
import 'package:enanas/announcement_view.dart';
import 'package:enanas/profile.dart';

import 'package:enanas/services/firestore_service.dart';
import 'package:enanas/services/user_service.dart';

import 'package:enanas/widgets/time_ago.dart';
import 'dart:io';

class AnnouncementPage extends StatefulWidget {
  const AnnouncementPage({super.key});

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  final FirestoreService _firestoreService = FirestoreService();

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
        actions: [],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getAnnouncementsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('No announcements yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return _buildAnnouncementCard(doc.id, data);
            },
          );
        },
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AnnouncementUploadPage(),
            ),
          );
        },
        backgroundColor: const Color(0xFFFDB300),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Announcement card widget
  Widget _buildAnnouncementCard(
    String docId,
    Map<String, dynamic> announcement,
  ) {
    final String? imagePath = announcement['image'];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AnnouncementViewPage(announcement: announcement, docId: docId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
          ),
        ),
        child: FutureBuilder<Map<String, dynamic>?>(
          future: UserService().getUserProfile(announcement['userId']),
          builder: (context, snapshot) {
            final profileData = snapshot.data;
            final String userName =
                profileData?['displayName'] ??
                announcement['userName'] ??
                'Unknown';
            final String? userImage =
                profileData?['profileImage'] ?? announcement['userImage'];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User info header
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProfilePage(userId: announcement['userId']),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      // User avatar
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFE5E7EB),
                        backgroundImage: userImage != null
                            ? (userImage.startsWith('http')
                                  ? NetworkImage(userImage)
                                  : AssetImage(userImage) as ImageProvider)
                            : null,
                        child: userImage == null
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
                              userName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0D1814),
                              ),
                            ),
                            const SizedBox(height: 2),
                            TimeAgo(
                              timestamp:
                                  announcement['dateTime'] ??
                                  announcement['time'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Title and Category
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        announcement['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D1814),
                        ),
                      ),
                    ),
                    if (announcement['category'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          announcement['category'],
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ),
                  ],
                ),

                // Image if exists
                if (imagePath != null && imagePath.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imagePath.startsWith('http')
                        ? Image.network(
                            imagePath,
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildImageError(),
                          )
                        : (imagePath.startsWith('assets')
                              ? Image.asset(
                                  imagePath,
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildImageError(),
                                )
                              : Image.file(
                                  File(imagePath),
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildImageError(),
                                )),
                  ),
                ],

                const SizedBox(height: 12),

                // Description
                Text(
                  announcement['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                    height: 1.5,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      width: double.infinity,
      height: 200,
      color: const Color(0xFFF3F4F6),
      child: const Icon(Icons.image, size: 48, color: Color(0xFF9CA3AF)),
    );
  }
}
