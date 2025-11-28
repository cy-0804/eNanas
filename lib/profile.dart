import 'package:flutter/material.dart';

void main() {
  runApp(ProfileApp());
}

class ProfileApp extends StatelessWidget {
  const ProfileApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(backgroundColor: Colors.white, body: ProfilePage()),
    );
  }
}

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 60),
              Center(
                child: Container(
                  padding: EdgeInsets.all(2), // 🔥 thinner black border
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black, // outer black border
                  ),
                  child: Container(
                    padding: EdgeInsets.all(3), // 🔥 white gap size
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white, // middle white ring
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundImage: NetworkImage(
                        'https://s3-alpha-sig.figma.com/img/e45d/62df/9e8e044e037bb7ddf9ffce61f316de12?Expires=1765152000&Key-Pair-Id=APKAQ4GOSFWCW27IBOMQ&Signature=fQaL67aaBNQFx9pHKT2MizkKoIrvVLURl-uhD9-IbGjEL~IrpySkQbvupt-pv3AL~EleiWI-265l68eOFaCoq75fZDdFwlojixTickjxHV6jsxEMSZmGr23c3wUpklilg4Dqb-WROhoG0bDLllto3KLA7IySnCU13MdGK6Ik-XodaeT7dPFcKS7y-c2ZveENNbEK7OkTV~9EQ1ok1jNgTADGOIlHf1OQye1Y9~dNX3vVBGlt76cKC4V3J-aaxIfVMapVdr--oXqTGgLUjiTkLUia2yWqNGoEn5fc10VyXaC8i2mxyCuycIMvsgpHBO6Mu3FRSNa3-JvJweDDABSZsQ__',
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Name, Role, Location
              Column(
                children: [
                  Text(
                    'Melissa Peters',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF242760),
                    ),
                  ),
                  Text(
                    'Entrepreneur',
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
                      SizedBox(width: 4),
                      Text(
                        'Selangor, Malaysia',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Shop Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Shop Name
                    Column(
                      children: [
                        Text(
                          'Shop Name:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Melissa\'s Store', // replace with actual shop name
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),

                    SizedBox(height: 24),

                    // Contact Number
                    Column(
                      children: [
                        Text(
                          'Contact Number:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text('+91-9556781395', style: TextStyle(fontSize: 16)),
                      ],
                    ),

                    SizedBox(height: 24),

                    // Shop Address
                    Column(
                      children: [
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

              SizedBox(height: 20),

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
                    SizedBox(width: 16), // spacing between icons
                    Image.asset(
                      'assets/img/instagram.png',
                      width: 40,
                      height: 40,
                    ),
                    SizedBox(width: 16),
                    Image.asset('assets/img/tiktok.png', width: 40, height: 40),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Edit Profile Button
              ElevatedButton(
                onPressed: () {},
                child: Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  foregroundColor: Colors.white, // sets text color
                  backgroundColor: Color(0xFF427662), // button background color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: TextStyle(fontSize: 16),
                ),
              ),

              SizedBox(height: 80), // for bottom nav spacing
            ],
          ),
        ),

        // Bottom Navigation
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            color: Colors.white,
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _bottomNavItem(Icons.home, 'Home', true),
                _bottomNavItem(Icons.campaign, 'Announcements', false),
                _bottomNavItem(Icons.eco, 'Farm', false),
                _bottomNavItem(Icons.person, 'Profile', false),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialIcon(IconData icon, Color color) {
    return CircleAvatar(
      backgroundColor: color.withOpacity(0.2),
      child: Icon(icon, color: color),
    );
  }

  Widget _socialIconAsset(String assetPath) {
    return Container(
      width: 50,
      height: 50,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        shape: BoxShape.circle,
      ),
      child: Image.asset(assetPath, fit: BoxFit.contain),
    );
  }

  Widget _bottomNavItem(IconData icon, String label, bool active) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: active ? Colors.blue : Colors.grey),
        Text(
          label,
          style: TextStyle(color: active ? Colors.blue : Colors.grey),
        ),
      ],
    );
  }
}
