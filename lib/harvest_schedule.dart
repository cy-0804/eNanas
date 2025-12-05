import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:enanas/farm_details.dart';
import 'package:intl/intl.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/manage_harvest.dart';
import 'package:enanas/models/plot_model.dart';
import 'package:enanas/edit_plot_details.dart';
import 'package:enanas/main_screen.dart';

class HarvestSchedulePage extends StatefulWidget {
  final String farmId;
  final String farmName;

  const HarvestSchedulePage({
    super.key,
    required this.farmId,
    required this.farmName,
  });

  @override
  State<HarvestSchedulePage> createState() => _HarvestSchedulePageState();
}

class _HarvestSchedulePageState extends State<HarvestSchedulePage> {
  int _selectedTab = 0; // 0: Harvest Planning Schedule, 1: Plot Details
  bool _isDeleting = false;
  final FarmService _farmService = FarmService();
  late Stream<DocumentSnapshot> _farmStream;
  late Stream<QuerySnapshot> _schedulesStream;
  late Stream<QuerySnapshot> _plotsStream;

  @override
  void initState() {
    super.initState();
    _farmStream = _farmService.getFarmStream(widget.farmId);
    _schedulesStream = _farmService.getHarvestSchedules(widget.farmId);
    _plotsStream = _farmService.getPlots(widget.farmId);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _farmStream,
      builder: (context, farmSnapshot) {
        FarmModel? currentFarm;
        if (farmSnapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${farmSnapshot.error}')),
          );
        }

        if (farmSnapshot.hasData && farmSnapshot.data!.exists) {
          final data = farmSnapshot.data!.data() as Map<String, dynamic>;
          final dateOp = data['dateOfOperation'];
          final dateOfOperation = (dateOp is Timestamp)
              ? dateOp.toDate()
              : DateTime.now(); // Fallback

          currentFarm = FarmModel(
            id: farmSnapshot.data!.id,
            name: data['farmName'] ?? '',
            location: data['location'] ?? '',
            registrationId: data['registrationId'] ?? '',
            sizeSqM: (data['size'] ?? 0).toString(),
            dateOfOperation: dateOfOperation,
            waterSource: data['waterSource'] ?? '',
            irrigationMethod: data['irrigationMethod'] ?? '',
            soilType: data['soilType'] ?? '',
            fertilizerProgram: data['fertilizerProgram'] ?? '',
            pestControl: data['pestControl'] ?? '',
            imageUrl: data['imagePath'] ?? '',
          );
        }

        if (farmSnapshot.hasData && !farmSnapshot.data!.exists) {
          if (_isDeleting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const Scaffold(body: Center(child: Text("Farm not found")));
        }

        if (farmSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (currentFarm == null) {
          return const Scaffold(
            body: Center(child: Text("Error loading farm data")),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _showDeleteConfirmationDialog(context),
              ),
            ],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  bottom: 100,
                ), // Space for bottom button
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- FARM INFO ----------------
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                currentFarm.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FarmDetailsView(
                                        farmId: widget.farmId,
                                        initialFarm: currentFarm,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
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
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    title: "Location",
                                    content: currentFarm.location,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildInfoCard(
                                    title: "Farm Size",
                                    content: "${currentFarm.sizeSqM} Acres",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ---------------- TABS ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          _buildTabItem(
                            index: 0,
                            title: "Harvest Planning Schedule",
                          ),
                          const SizedBox(width: 20),
                          _buildTabItem(index: 1, title: "Plot Details"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ---------------- TAB CONTENT ----------------
                    if (_selectedTab == 0) ...[
                      // ---------------- SCHEDULE OVERVIEW TITLE ----------------
                      const Center(
                        child: Text(
                          "Schedule Overview",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ---------------- SCHEDULE LIST ----------------
                      StreamBuilder<QuerySnapshot>(
                        stream: _schedulesStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Text('Error: ${snapshot.error}'),
                            );
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final schedules = snapshot.data?.docs ?? [];

                          if (schedules.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: const [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      "No schedule data available",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: schedules.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final plotName =
                                  data['plotName'] ?? 'Unknown Plot';
                              final yieldVal = data['yield'] ?? '0';
                              final status = data['status'] ?? 'Scheduled';
                              final timestamp = data['estimatedDate'];
                              final actualTimestamp = data['actualHarvestDate'];

                              String dateStr = 'N/A';
                              String daysUntilStr = '';
                              String? actualDateStr;

                              if (actualTimestamp != null &&
                                  actualTimestamp is Timestamp) {
                                actualDateStr = DateFormat(
                                  'dd/MM/yyyy',
                                ).format(actualTimestamp.toDate());
                              }

                              if (timestamp != null && timestamp is Timestamp) {
                                final date = timestamp.toDate();
                                dateStr = DateFormat('dd/MM/yyyy').format(date);

                                if (status == 'Harvested') {
                                  daysUntilStr = 'Harvested';
                                } else {
                                  final now = DateTime.now();
                                  final difference = date
                                      .difference(now)
                                      .inDays;
                                  if (difference > 0) {
                                    daysUntilStr =
                                        '$difference days until\nharvest';
                                  } else if (difference == 0) {
                                    daysUntilStr = 'Harvest today';
                                  } else {
                                    daysUntilStr = 'Overdue';
                                  }
                                }
                              }

                              return _buildScheduleItem(
                                plotName: plotName,
                                daysUntil: daysUntilStr,
                                date: dateStr,
                                yield: '$yieldVal tonnes/ha',
                                status: status,
                                actualDate: actualDateStr,
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ] else ...[
                      // ---------------- PLOT DETAILS CONTENT ----------------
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
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          "Select a plot to edit details",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      StreamBuilder<QuerySnapshot>(
                        stream: _plotsStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Text('Error: ${snapshot.error}'),
                            );
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final plots = snapshot.data?.docs ?? [];

                          if (plots.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: const [
                                    Icon(
                                      Icons.grid_on_outlined,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      "No plots available",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: plots.map((doc) {
                              final plot = PlotModel.fromFirestore(doc);
                              return _buildPlotCard(
                                context,
                                currentFarm!,
                                plot,
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

              // ---------------- BOTTOM BUTTON ----------------
              if (_selectedTab == 0)
                Positioned(
                  bottom: 20,
                  left: 16,
                  right: 16,
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ManageHarvestScheduleView(farm: currentFarm!),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF678D78),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Manage Harvest Planning Schedule",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabItem({required int index, required String title}) {
    final bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: isSelected ? const Color(0xFF427662) : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 2,
            width: title.length * 7.0, // Approximate width based on text length
            color: isSelected ? const Color(0xFF427662) : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String content}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem({
    required String plotName,
    required String daysUntil,
    required String date,
    required String yield,
    String? status,
    String? actualDate,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left side: Plot info
          SizedBox(
            width: 80, // Reduced width
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plotName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  daysUntil,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ), // Smaller font
                ),
              ],
            ),
          ),
          // Vertical Divider
          Container(height: 50, width: 1, color: Colors.grey.shade300),
          const SizedBox(width: 12), // Reduced spacing
          // Right side: Date and Yield
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        "Estimated Harvest Date",
                        style: TextStyle(
                          color: Color(0xFF427662),
                          fontSize: 11, // Smaller font
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9), // Light Green
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        date,
                        style: const TextStyle(
                          fontSize: 11, // Smaller font
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (status == 'Harvested' && actualDate != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: Text(
                          "Actual Harvest Date",
                          style: TextStyle(
                            color: Color(0xFF427662),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          actualDate,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  "Estimated yield of $yield.",
                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlotCard(BuildContext context, FarmModel farm, PlotModel plot) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditPlotDetailsView(farm: farm, plot: plot),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                plot.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    title: "Plot Size",
                    content: "${plot.size} m²",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    title: "Pineapple Variety",
                    content: plot.variety,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Farm'),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text('Are you sure you want to delete this farm?'),
                Text(
                  'This action cannot be undone and will delete all associated plots and schedules.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); // Close dialog
                try {
                  // Show loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext loadingContext) {
                      return const Center(child: CircularProgressIndicator());
                    },
                  );

                  setState(() {
                    _isDeleting = true;
                  });

                  await _farmService.deleteFarm(widget.farmId);

                  // Close loading indicator
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }

                  // Go back to MainScreen (Home)
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MainScreen(),
                      ),
                      (route) => false,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Farm deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  // Close loading indicator if open
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error deleting farm: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}
