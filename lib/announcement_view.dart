import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:enanas/services/firestore_service.dart';
import 'dart:io';

class AnnouncementViewPage extends StatefulWidget {
  final Map<String, dynamic> announcement;
  final String? docId;

  const AnnouncementViewPage({super.key, required this.announcement, this.docId});

  @override
  State<AnnouncementViewPage> createState() => _AnnouncementViewPageState();
}

class _AnnouncementViewPageState extends State<AnnouncementViewPage> {
  late bool isLiked;
  late int likes;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    isLiked = widget.announcement['isLiked'] ?? false;
    // Handle both String and int for backward compatibility/safety
    var likesData = widget.announcement['likes'];
    if (likesData is String) {
      if (likesData.contains('k')) {
         likes = (double.parse(likesData.replaceAll('k', '')) * 1000).toInt();
      } else {
         likes = int.tryParse(likesData) ?? 0;
      }
    } else {
      likes = likesData ?? 0;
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
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFE5E7EB),
                  backgroundImage: widget.announcement['userImage'] != null
                      ? (widget.announcement['userImage'].startsWith('http')
                          ? NetworkImage(widget.announcement['userImage'])
                          : AssetImage(widget.announcement['userImage']) as ImageProvider)
                      : null,
                  child: widget.announcement['userImage'] == null
                      ? const Icon(Icons.person, color: Color(0xFF9CA3AF))
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.announcement['userName'] ?? 'Unknown User',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D1814),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.announcement['time'] ?? 'Just now',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Title
            Text(
              widget.announcement['title'] ?? 'No Title',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D1814),
              ),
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
                        errorBuilder: (context, error, stackTrace) => _buildImageError(),
                      )
                    : (imagePath.startsWith('assets')
                        ? Image.asset(
                            imagePath,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildImageError(),
                          )
                        : Image.file(
                            File(imagePath),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildImageError(),
                          )
                      ),
              ),

            if (imagePath != null && imagePath.isNotEmpty) const SizedBox(height: 20),

            // Description
            Text(
              widget.announcement['description'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF374151),
                height: 1.6,
              ),
            ),

            const SizedBox(height: 24),

            // Interaction Buttons
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // Store current state before local update for Firestore call
                    final bool wasLiked = isLiked;
                    final int currentLikes = likes;

                    setState(() {
                      if (isLiked) {
                        likes--;
                        isLiked = false;
                      } else {
                        likes++;
                        isLiked = true;
                      }
                    });

                    if (widget.docId != null) {
                      // Call Firestore service with the state *before* the local flip
                      _firestoreService.toggleLike(widget.docId!, wasLiked, currentLikes);
                    }
                  },
                  child: Row(
                    children: [
                      Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 24,
                        color: isLiked ? Colors.red : const Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        likes > 1000 ? '${(likes / 1000).toStringAsFixed(1)}k' : likes.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: () {
                    Share.share(
                      'Check out this announcement: ${widget.announcement['title']}\n\n${widget.announcement['description']}',
                    );
                  },
                  child: const Icon(Icons.share_outlined, size: 24, color: Color(0xFF6B7280)),
                ),
              ],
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
      color: const Color(0xFFF3F4F6),
      child: const Icon(
        Icons.image,
        size: 48,
        color: Color(0xFF9CA3AF),
      ),
    );
  }
}
