import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:enanas/services/firestore_service.dart';
import 'package:enanas/services/auth_service.dart';

class AnnouncementUploadPage extends StatefulWidget {
  const AnnouncementUploadPage({super.key});

  @override
  State<AnnouncementUploadPage> createState() => _AnnouncementUploadPageState();
}

class _AnnouncementUploadPageState extends State<AnnouncementUploadPage> {
  String? selectedCategory;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> categories = ['General', 'Urgent', 'Event', 'News'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool _isPickingImage = false;

  Future<void> _pickImage() async {
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Make an Announcement',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Upload Area
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF9CA3AF)),
                      ),
                      child: _imageFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _imageFile!,
                                width: double.infinity,
                                height: 180,
                                fit: BoxFit.cover,
                              ),
                            )
                          : CustomPaint(
                              painter: DashedRectPainter(
                                color: const Color(0xFF6B7280),
                                strokeWidth: 1.5,
                                gap: 5.0,
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.upload_file,
                                      size: 40,
                                      color: Color(0xFF6B7280),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Upload image',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title Field
                  const Text(
                    'Title',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Title',
                      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Category Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD1D5DB)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategory,
                        hint: const Text(
                          'Choose Category',
                          style: TextStyle(color: Color(0xFF374151)),
                        ),
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        items: categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedCategory = newValue;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Description Field
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: 'Description',
                      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Post Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_titleController.text.isEmpty ||
                            _descriptionController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fill in all fields'),
                            ),
                          );
                          return;
                        }

                        // Show loading indicator
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) =>
                              const Center(child: CircularProgressIndicator()),
                        );

                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) {
                          if (context.mounted) {
                            Navigator.pop(context); // Pop loading dialog
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('You must be logged in to post.'),
                              ),
                            );
                          }
                          return;
                        }

                        // Ensure user profile exists in Firestore (lazy creation)
                        await AuthService().ensureUserProfileExists(user);

                        try {
                          String? imageUrl;
                          if (_imageFile != null) {
                            final fileName =
                                'announcements/${DateTime.now().millisecondsSinceEpoch}.jpg';
                            final storageRef = FirebaseStorage.instance
                                .ref()
                                .child(fileName);

                            debugPrint('Starting upload to: $fileName');

                            final uploadTask = storageRef.putFile(_imageFile!);

                            try {
                              final snapshot = await uploadTask;
                              if (snapshot.state == TaskState.success) {
                                debugPrint('Upload success, getting URL...');
                                imageUrl = await storageRef.getDownloadURL();
                                debugPrint('Got URL: $imageUrl');
                              } else {
                                debugPrint(
                                  'Upload failed with state: ${snapshot.state}',
                                );
                                throw Exception(
                                  'Upload failed with state: ${snapshot.state}',
                                );
                              }
                            } catch (e) {
                              debugPrint('Upload error details: $e');
                              throw Exception('Failed to upload image: $e');
                            }
                          }

                          await FirestoreService().addAnnouncement({
                            'userId': user
                                .uid, // Required for security rules and delete functionality
                            'userName': user.displayName ?? 'Anonymous',
                            'userImage':
                                user.photoURL ??
                                'https://ui-avatars.com/api/?name=${user.displayName ?? 'User'}&background=0D8ABC&color=fff',
                            'time': 'Just now',
                            'dateTime': DateTime.now(),
                            'title': _titleController.text,
                            'image': imageUrl,
                            'description': _descriptionController.text,
                            'category': selectedCategory ?? 'General',
                            'likes': 0,
                            'isLiked': false,
                          });

                          if (context.mounted) {
                            Navigator.pop(context); // Pop loading dialog
                            Navigator.pop(context); // Pop upload page
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.pop(context); // Pop loading dialog
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0C512D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Post Announcement',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for Dashed Border
class DashedRectPainter extends CustomPainter {
  final double strokeWidth;
  final Color color;
  final double gap;

  DashedRectPainter({
    this.strokeWidth = 1.0,
    this.color = Colors.black,
    this.gap = 5.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint dashedPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    double x = size.width;
    double y = size.height;

    Path _topPath = getDashedPath(
      a: const Point(0, 0),
      b: Point(x, 0),
      gap: gap,
    );

    Path _rightPath = getDashedPath(a: Point(x, 0), b: Point(x, y), gap: gap);

    Path _bottomPath = getDashedPath(a: Point(0, y), b: Point(x, y), gap: gap);

    Path _leftPath = getDashedPath(
      a: const Point(0, 0),
      b: Point(0, y),
      gap: gap,
    );

    canvas.drawPath(_topPath, dashedPaint);
    canvas.drawPath(_rightPath, dashedPaint);
    canvas.drawPath(_bottomPath, dashedPaint);
    canvas.drawPath(_leftPath, dashedPaint);
  }

  Path getDashedPath({
    required Point a,
    required Point b,
    required double gap,
  }) {
    Size size = Size(b.x - a.x, b.y - a.y);
    Path path = Path();
    path.moveTo(a.x, a.y);
    bool shouldDraw = true;
    Point currentPoint = Point(a.x, a.y);

    if (a.y == b.y) {
      // Horizontal
      while (currentPoint.x < b.x) {
        if (shouldDraw) {
          path.lineTo(currentPoint.x + gap, currentPoint.y);
        } else {
          path.moveTo(currentPoint.x + gap, currentPoint.y);
        }
        shouldDraw = !shouldDraw;
        currentPoint = Point(currentPoint.x + gap, currentPoint.y);
      }
    } else {
      // Vertical
      while (currentPoint.y < b.y) {
        if (shouldDraw) {
          path.lineTo(currentPoint.x, currentPoint.y + gap);
        } else {
          path.moveTo(currentPoint.x, currentPoint.y + gap);
        }
        shouldDraw = !shouldDraw;
        currentPoint = Point(currentPoint.x, currentPoint.y + gap);
      }
    }

    return path;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}

class Point {
  final double x, y;
  const Point(this.x, this.y);
}
