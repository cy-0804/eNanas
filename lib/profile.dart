import 'package:flutter/material.dart';
import 'package:enanas/registration.dart';


void main() {
  runApp(const ProfileApp());
}

class ProfileApp extends StatelessWidget {
  const ProfileApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(backgroundColor: Colors.white, body: ProfilePage()),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String name;
  final String role;
  final String location;
  final String? profileImage;
  final bool isCurrentUser;

  const ProfilePage({
    super.key,
    this.name = 'Melissa Peters',
    this.role = 'Entrepreneur',
    this.location = 'Selangor, Malaysia',
    this.profileImage,
    this.isCurrentUser = true,
  });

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
        // No actions needed as settings is now a main tab
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: isCurrentUser ? 60 : 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(2), // 🔥 thinner black border
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black, // outer black border
                ),
                child: Container(
                  padding: const EdgeInsets.all(3), // 🔥 white gap size
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white, // middle white ring
                  ),
                  child: CircleAvatar(
                    radius: 70,
                    backgroundImage: profileImage != null
                        ? (profileImage!.startsWith('http')
                            ? NetworkImage(profileImage!)
                            : AssetImage(profileImage!) as ImageProvider)
                        : const NetworkImage(
                            'https://ui-avatars.com/api/?name=Melissa+Peters&background=0D8ABC&color=fff',
                          ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Name, Role, Location
            Column(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF242760),
                  ),
                ),
                Text(
                  role,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 18,
                      color: Colors.grey[700],
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        location,
                        style: TextStyle(color: Colors.grey[700]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Shop Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Shop Name
                  Column(
                    children: const [
                      Text(
                        'Shop Address:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lembaga Perumahan Melaka\nNo. 9 - 1, Jalan TU 49A,\nKompleks Komersial Boulevard,\nTaman Tasik Utama,\n75450 Ayer Keroh, Melaka',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Social Icons Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center, // center them
                children: [
                  Image.asset(
                    'assets/img/facebook.png',
                    width: 40,
                    height: 40,
                  ),
                  const SizedBox(width: 16), // spacing between icons
                  Image.asset(
                    'assets/img/instagram.png',
                    width: 40,
                    height: 40,
                  ),
                  const SizedBox(width: 16),
                  Image.asset('assets/img/tiktok.png', width: 40, height: 40),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Edit Profile Button (Only for current user)
            if (isCurrentUser)
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  foregroundColor: Colors.white, // sets text color
                  backgroundColor: const Color(0xFF427662), // button background color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text('Edit Profile'),
              ),

            const SizedBox(height: 80), // for bottom nav spacing
          ],
        ),
      ),
    );
  }
}
