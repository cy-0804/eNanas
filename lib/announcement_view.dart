import 'package:flutter/material.dart';
import 'package:enanas/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:enanas/profile.dart';
import 'package:enanas/services/user_service.dart';
import 'package:enanas/widgets/time_ago.dart';

class AnnouncementViewPage extends StatefulWidget {
  final Map<String, dynamic> announcement;
  final String? docId;

  const AnnouncementViewPage({
    super.key,
    required this.announcement,
    this.docId,
  });

  @override
  State<AnnouncementViewPage> createState() => _AnnouncementViewPageState();
}

class _AnnouncementViewPageState extends State<AnnouncementViewPage> {
  final FirestoreService _firestoreService = FirestoreService();
  Future<Map<String, dynamic>?>? _profileFuture;

  @override
  void initState() {
    super.initState();

    if (widget.announcement['userId'] != null) {
      _profileFuture = UserService().getUserProfile(
        widget.announcement['userId'],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? imagePath = widget.announcement['image'];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Announcement',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // Show delete button only if current user is the owner
          if (widget.announcement['userId'] ==
              FirebaseAuth.instance.currentUser?.uid)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                // Confirm deletion
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Announcement'),
                    content: const Text(
                      'Are you sure you want to delete this announcement?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true &&
                    widget.docId != null &&
                    context.mounted) {
                  try {
                    await _firestoreService.deleteAnnouncement(widget.docId!);
                    if (context.mounted) {
                      Navigator.pop(context); // Return to previous screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Announcement deleted successfully'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error deleting announcement: $e'),
                        ),
                      );
                    }
                  }
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<Map<String, dynamic>?>(
              future: _profileFuture,
              builder: (context, snapshot) {
                final profileData = snapshot.data;
                final String userName =
                    profileData?['displayName'] ??
                    widget.announcement['userName'] ??
                    'Unknown User';
                final String? userImage =
                    profileData?['profileImage'] ??
                    widget.announcement['userImage'];
                final String? shopName = profileData?['shopName'];
                final String? contactNumber = profileData?['contactNumber'];

                return GestureDetector(
                  onTap: () {
                    if (widget.announcement['userId'] != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfilePage(
                            userId: widget.announcement['userId'],
                          ),
                        ),
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFE5E7EB),
                            backgroundImage: userImage != null
                                ? (userImage.startsWith('http')
                                      ? NetworkImage(userImage)
                                      : AssetImage(userImage) as ImageProvider)
                                : null,
                            child: userImage == null
                                ? const Icon(
                                    Icons.person,
                                    color: Color(0xFF9CA3AF),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0D1814),
                                ),
                              ),
                              const SizedBox(height: 2),
                              TimeAgo(
                                timestamp:
                                    widget.announcement['dateTime'] ??
                                    widget.announcement['time'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (shopName != null && shopName.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.store,
                              size: 16,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              shopName,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4B5563),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (contactNumber != null &&
                          contactNumber.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.phone,
                              size: 16,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              contactNumber,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Title and Category
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.announcement['title'] ?? 'No Title',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D1814),
                    ),
                  ),
                ),
                if (widget.announcement['category'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      widget.announcement['category'],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Image
            if (imagePath != null && imagePath.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imagePath.startsWith('http')
                    ? Image.network(
                        imagePath,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildImageError(),
                      )
                    : (imagePath.startsWith('assets')
                          ? Image.asset(
                              imagePath,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildImageError(),
                            )
                          : Image.file(
                              File(imagePath),
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildImageError(),
                            )),
              ),

            if (imagePath != null && imagePath.isNotEmpty)
              const SizedBox(height: 20),

            // Description
            Text(
              widget.announcement['description'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF374151),
                height: 1.6,
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      width: double.infinity,
      height: 200,
      color: Colors.grey[200],
      child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
    );
  }
}
