import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/models/harvest_schedule_model.dart';
import 'package:enanas/new_harvest.dart';
import 'package:enanas/harvest_planning.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:intl/intl.dart';

class ManageHarvestScheduleView extends StatefulWidget {
  final FarmModel farm;

  const ManageHarvestScheduleView({super.key, required this.farm});

  @override
  State<ManageHarvestScheduleView> createState() =>
      _ManageHarvestScheduleViewState();
}

class _ManageHarvestScheduleViewState extends State<ManageHarvestScheduleView> {
  final FarmService _farmService = FarmService();

  // Clickable schedule card
  Widget _buildScheduleCard(
    BuildContext context,
    HarvestScheduleModel schedule,
  ) {
    return GestureDetector(
      onTap: () {
        // Navigation to Edit/View Specific Schedule
        Navigator.push(
          context,
          MaterialPageRoute(
            // Pass the specific schedule data to the Harvest Planning Page
            builder: (context) =>
                HarvestPlanningPage(farm: widget.farm, schedule: schedule),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8F9),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  schedule.plotName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0D1814),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), // Light Green
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    schedule.estimatedDate,
                    style: const TextStyle(
                      color: Color(0xFF427662), // Dark Green
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (schedule.plantingDate != null)
              _buildInfoRow('Planting Date:', schedule.plantingDate!),
            if (schedule.status != 'Harvested')
              _buildInfoRow(
                'Days Until Harvest:',
                '${schedule.daysUntil} day${schedule.daysUntil == 1 ? '' : 's'}',
              ),
            if (schedule.status == 'Harvested') ...[
              _buildInfoRow('Estimated Harvest Date:', schedule.estimatedDate),
              if (schedule.actualHarvestDate != null)
                _buildInfoRow(
                  'Actual Harvest Date:',
                  schedule.actualHarvestDate!,
                ),
            ],
            _buildInfoRow('Estimated Yield:', schedule.estimatedYield),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF0D1814).withValues(alpha: 0.5),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, color: Color(0xFF0D1814)),
          ),
        ],
      ),
    );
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
      ),
      body: Stack(
        children: [
          // Main Scrollable Content
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                // Schedule Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        "Harvest Planning Schedule",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D1814),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Select a scheduled harvest that you would like to manage.",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      // Schedule Cards List
                      StreamBuilder<QuerySnapshot>(
                        stream: _farmService.getHarvestSchedules(
                          widget.farm.id,
                        ),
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

                          final docs = snapshot.data?.docs ?? [];
                          if (docs.isEmpty) {
                            return const Center(
                              child: Text('No harvest schedules found.'),
                            );
                          }

                          return Column(
                            children: docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final timestamp = data['estimatedDate'];
                              String dateStr = 'N/A';
                              int daysUntil = 0;

                              if (timestamp != null && timestamp is Timestamp) {
                                final date = timestamp.toDate();
                                dateStr = DateFormat('dd/MM/yyyy').format(date);
                                daysUntil = date
                                    .difference(DateTime.now())
                                    .inDays;
                              }

                              String? actualDateStr;
                              final actualTimestamp = data['actualHarvestDate'];
                              if (actualTimestamp != null &&
                                  actualTimestamp is Timestamp) {
                                actualDateStr = DateFormat(
                                  'dd/MM/yyyy',
                                ).format(actualTimestamp.toDate());
                              }

                              String? plantingDateStr;
                              final plantingTimestamp = data['plantingDate'];
                              if (plantingTimestamp != null &&
                                  plantingTimestamp is Timestamp) {
                                plantingDateStr = DateFormat(
                                  'dd/MM/yyyy',
                                ).format(plantingTimestamp.toDate());
                              }

                              final schedule = HarvestScheduleModel(
                                id: doc.id,
                                plotId: data['plotId'] ?? '',
                                plotName: data['plotName'] ?? 'Unknown',
                                estimatedDate: dateStr,
                                daysUntil: daysUntil,
                                estimatedYield:
                                    '${data['yield'] ?? 0} tonnes/ha',
                                duration: data['duration'] ?? '',
                                status: data['status'] ?? 'Scheduled',
                                actualHarvestDate: actualDateStr,
                                plantingDate: plantingDateStr,
                              );

                              return _buildScheduleCard(context, schedule);
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Add Button
          Positioned(
            right: 16,
            bottom: 30,
            child: FloatingActionButton(
              heroTag: 'addHarvest',
              // Navigation to New Harvest Setup Page
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // Pass farm context to the setup page
                    builder: (context) =>
                        NewHarvestSchedulePage(farm: widget.farm),
                  ),
                );
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade600,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Icon(Icons.add, size: 28, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
