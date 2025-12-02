import 'package:flutter/material.dart';
import 'package:enanas/widgets/app_bottom_nav.dart';

// Model for Plot Data
class PlotModel {
  final String id;
  final String name;
  final String size;
  final String variety;
  final String status;

  PlotModel({
    required this.id,
    required this.name,
    required this.size,
    required this.variety,
    this.status = 'Active',
  });
}

class PlotDetailsView extends StatefulWidget {
  final String farmName;

  const PlotDetailsView({super.key, required this.farmName});

  @override
  State<PlotDetailsView> createState() => _PlotDetailsViewState();
}

class _PlotDetailsViewState extends State<PlotDetailsView> {
  // Mock Data matching the uploaded image
  final List<PlotModel> _plotData = [
    PlotModel(
      id: 'p1',
      name: 'Plot A-South',
      size: '1000 m²',
      variety: 'Josapine',
    ),
    PlotModel(id: 'p2', name: 'Plot B-West', size: '1000 m²', variety: 'MD2'),
    PlotModel(
      id: 'p3',
      name: 'Plot C-North',
      size: '1000 m²',
      variety: 'Moris',
    ),
  ];

  int _activeTab = 1; // Default to Plot Details tab
  int _bottomNavIndex = 2; // Farm tab is active

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Main Content
            Positioned.fill(
              bottom: 80, // Leave space for bottom nav
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Header with Back Button and Farm Name ---
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.farmName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: const [
                              Text(
                                "More Details",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios, size: 10),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- Info Boxes ---
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoBox(
                            "Location",
                            "Jalan Sungai Tiram,\nJohor Darul Ta'zim",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _buildInfoBox("Farm Size", "10000 m²")),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- Tabs ---
                    Row(
                      children: [
                        _buildTabItem("Harvest Planning Schedule", 0),
                        const SizedBox(width: 24),
                        _buildTabItem("Plot Details", 1),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- Tab Content ---
                    if (_activeTab == 1) ...[
                      // *** Center Bold Title ***
                      const Center(
                        child: Text(
                          "Plot Details",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      ..._plotData.map((plot) => _buildPlotCard(plot)).toList(),
                    ] else
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Text("Harvest Planning Schedule Content"),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 2. Bottom Navigation
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AppBottomNav(
                currentIndex: _bottomNavIndex,
                onTap: (index) {
                  setState(() {
                    _bottomNavIndex = index;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade400,
        ), // Darker border as requested
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    final bool isActive = _activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isActive
                  ? const Color(0xFF0C512D)
                  : Colors.grey, // Updated color to match AppBottomNav
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          if (isActive)
            Container(
              height: 2,
              width: 40, // Fixed width indicator
              color: const Color(0xFF0C512D), // Updated color
            ),
        ],
      ),
    );
  }

  Widget _buildPlotCard(PlotModel plot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100], // Changed to light gray
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ), // Slightly darker border for contrast
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              plot.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInfoBox("Plot Size", plot.size)),
              const SizedBox(width: 12),
              Expanded(child: _buildInfoBox("Pineapple Variety", plot.variety)),
            ],
          ),
        ],
      ),
    );
  }
}
