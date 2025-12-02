import 'package:flutter/material.dart';
import 'package:enanas/farm_setup1.dart';
import 'package:enanas/harvest_schedule.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/services/farm_service.dart';

class FarmPage extends StatefulWidget {
  const FarmPage({super.key});

  @override
  State<FarmPage> createState() => _FarmPageState();
}

class _FarmPageState extends State<FarmPage> {
  final FarmService _farmService = FarmService();
  late Stream<QuerySnapshot> _farmsStream;

  @override
  void initState() {
    super.initState();
    _farmsStream = _farmService.getFarmsStream();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Custom Header with increased padding
          Padding(
            padding: const EdgeInsets.only(
              top: 100, // Increased top padding
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: const Text(
              'My Farms',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: _farmsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final farms = snapshot.data?.docs ?? [];

                  if (farms.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.agriculture_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No farms yet",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Tap the + button to add one",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 80,
                    ), // Add bottom padding for FAB/Nav
                    itemCount: farms.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio:
                              1.0, // Square aspect ratio for the boxes
                        ),
                    itemBuilder: (context, index) {
                      final farmData =
                          farms[index].data() as Map<String, dynamic>;
                      // Add ID to data for easier access
                      farmData['id'] = farms[index].id;
                      return _buildFarmCard(farmData);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FarmSetup1Page()),
          );
        },
        backgroundColor: const Color(0xFFFFC107), // Amber/Yellow color
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildFarmCard(Map<String, dynamic> farm) {
    final String name = farm['farmName'] ?? 'Unnamed Farm';
    final String size = farm['size']?.toString() ?? '0';
    final String farmId = farm['id'] ?? '';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HarvestSchedulePage(farmId: farmId, farmName: name),
          ),
        );
      },
      borderRadius: BorderRadius.circular(
        16,
      ), // Match container radius for ripple
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9), // Light green background
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.spa, // Cute leaf icon
              size: 48,
              color: Color(0xFF4CAF50), // Darker green for icon
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$size Acres',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
