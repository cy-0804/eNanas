import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/services/farm_service.dart';

import 'package:enanas/edit_farm_details.dart';

class FarmDetailsView extends StatefulWidget {
  final String farmId;
  final FarmModel? initialFarm;

  const FarmDetailsView({super.key, required this.farmId, this.initialFarm});

  @override
  State<FarmDetailsView> createState() => _FarmDetailsViewState();
}

class _FarmDetailsViewState extends State<FarmDetailsView> {
  final FarmService _farmService = FarmService();

  Widget _buildDetailField({
    required String label,
    required String value,
    IconData? suffixIcon,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE4E7E6), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF0D1814),
                    ),
                  ),
                ),
                if (suffixIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Icon(
                      suffixIcon,
                      size: 20,
                      color: Colors.grey.shade500,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _farmService.getFarmStream(widget.farmId),
      builder: (context, snapshot) {
        FarmModel? farm = widget.initialFarm;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final dateOp = data['dateOfOperation'];
          final dateOfOperation = (dateOp is Timestamp)
              ? dateOp.toDate()
              : DateTime.now();

          farm = FarmModel(
            id: snapshot.data!.id,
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
            imageUrl:
                data['imagePath'] ??
                '', // Note: Using imagePath as URL for now or placeholder
          );
        }

        if (snapshot.hasData && !snapshot.data!.exists) {
          return const Scaffold(body: Center(child: Text("Farm not found")));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (farm == null) {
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
            title: const Text(
              'Farm Details',
              style: TextStyle(
                color: Color(0xFF0D1814),
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- General Details ---
                _buildDetailField(label: 'Farm Name', value: farm.name),

                // Location
                _buildDetailField(label: 'Location', value: farm.location),

                _buildDetailField(
                  label: 'LPNM Registration ID',
                  value: farm.registrationId.isEmpty
                      ? "N/A"
                      : farm.registrationId,
                ),
                _buildDetailField(label: 'Size in m²', value: farm.sizeSqM),

                // Date of Operation
                _buildDetailField(
                  label: 'Date of Operation',
                  value: farm.operationDateString,
                  suffixIcon: Icons.calendar_today_outlined,
                ),

                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 30),

                // --- Agronomic Details ---
                _buildDetailField(
                  label: 'Water Source',
                  value: farm.waterSource,
                ),
                _buildDetailField(
                  label: 'Irrigation Method',
                  value: farm.irrigationMethod,
                ),
                _buildDetailField(label: 'Soil Type', value: farm.soilType),
                _buildDetailField(
                  label: 'Fertilizer Program',
                  value: farm.fertilizerProgram,
                ),
                _buildDetailField(
                  label: 'Pest Control',
                  value: farm.pestControl,
                ),

                // Edit Button at the bottom
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditFarmDetailsPage(
                            farm: farm!,
                            farmId: widget.farmId,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text(
                      'Edit Farm Details',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF427662), // Muted Green
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
