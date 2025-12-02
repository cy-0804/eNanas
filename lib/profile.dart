import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:enanas/services/user_service.dart';
import 'package:enanas/edit_profile.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  final String? userId;

  const ProfilePage({super.key, this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserService _userService = UserService();
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  bool _isCurrentUser = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final targetUserId = widget.userId ?? currentUser?.uid;

    if (targetUserId == null) {
      setState(() => _isLoading = false);
      return;
    }

    _isCurrentUser = currentUser?.uid == targetUserId;

    try {
      final data = await _userService.getUserProfile(targetUserId);
      if (mounted) {
        setState(() {
          _profileData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
      }
    }
  }

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(
      urlString.startsWith('http') ? urlString : 'https://$urlString',
    );
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_profileData == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text("User not found")),
      );
    }

    final String name =
        _profileData!['displayName'] ?? _profileData!['username'] ?? 'Unknown';
    final String role =
        _profileData!['role'] ?? 'Entrepreneur'; // Default or from DB
    final String location =
        _profileData!['state'] != null && _profileData!['city'] != null
        ? '${_profileData!['city']}, ${_profileData!['state']}'
        : (_profileData!['address'] ?? 'Malaysia');
    final String? profileImage = _profileData!['profileImage'];
    final String addressLine1 = _profileData!['shopAddress'] ?? '';
    final String postcode = _profileData!['shopPostcode'] ?? '';
    final String city = _profileData!['shopCity'] ?? '';
    final String state = _profileData!['shopState'] ?? '';

    final String addressLine2 = [
      postcode,
      city,
    ].where((s) => s.isNotEmpty).join(' ');
    final String addressLine3 = state;

    final bool hasAddress =
        addressLine1.isNotEmpty ||
        addressLine2.isNotEmpty ||
        addressLine3.isNotEmpty;

    final String shopName =
        _profileData!['shopName'] ?? 'No shop name provided';
    final String contactNumber =
        _profileData!['contactNumber'] ?? 'No contact number';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: CircleAvatar(
                    radius: 70,
                    backgroundImage:
                        profileImage != null && profileImage.isNotEmpty
                        ? (profileImage.startsWith('http')
                              ? NetworkImage(profileImage)
                              : AssetImage(profileImage) as ImageProvider)
                        : null,
                    child: profileImage == null || profileImage.isEmpty
                        ? const Icon(Icons.person, size: 70, color: Colors.grey)
                        : null,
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
                    Icon(Icons.location_on, size: 18, color: Colors.grey[700]),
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
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, size: 18, color: Colors.grey[700]),
                    const SizedBox(width: 4),
                    Text(
                      contactNumber,
                      style: TextStyle(color: Colors.grey[700]),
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
                  Column(
                    children: [
                      const Text(
                        'Shop Name:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shopName,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Shop Address:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (hasAddress) ...[
                        if (addressLine1.isNotEmpty)
                          Text(
                            addressLine1,
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        if (addressLine2.isNotEmpty)
                          Text(
                            addressLine2,
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        if (addressLine3.isNotEmpty)
                          Text(
                            addressLine3,
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                      ] else
                        const Text(
                          'No shop address provided',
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_profileData!['facebook'] != null &&
                      _profileData!['facebook'].isNotEmpty)
                    GestureDetector(
                      onTap: () => _launchUrl(_profileData!['facebook']),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/img/facebook.png',
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                  if (_profileData!['instagram'] != null &&
                      _profileData!['instagram'].isNotEmpty)
                    GestureDetector(
                      onTap: () => _launchUrl(_profileData!['instagram']),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/img/instagram.png',
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                  if (_profileData!['tiktok'] != null &&
                      _profileData!['tiktok'].isNotEmpty)
                    GestureDetector(
                      onTap: () => _launchUrl(_profileData!['tiktok']),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Image.asset(
                          'assets/img/tiktok.png',
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Edit Profile Button (Only for current user)
            if (_isCurrentUser)
              ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfilePage(),
                    ),
                  );
                  _loadProfile(); // Refresh data after editing
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  foregroundColor: Colors.white,
                  backgroundColor: const Color(0xFF427662),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text('Edit Profile'),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
