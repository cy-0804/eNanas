import 'package:flutter/material.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/services/farm_service.dart';

class EditFarmDetailsPage extends StatefulWidget {
  final FarmModel farm;
  final String farmId;

  const EditFarmDetailsPage({
    super.key,
    required this.farm,
    required this.farmId,
  });

  @override
  State<EditFarmDetailsPage> createState() => _EditFarmDetailsPageState();
}

class _EditFarmDetailsPageState extends State<EditFarmDetailsPage> {
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _sizeController;
  late TextEditingController _waterSourceController;
  late TextEditingController _irrigationController;
  late TextEditingController _soilTypeController;
  late TextEditingController _fertilizerController;
  late TextEditingController _pestControlController;

  final FarmService _farmService = FarmService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.farm.name);
    _locationController = TextEditingController(text: widget.farm.location);
    _sizeController = TextEditingController(text: widget.farm.sizeSqM);
    _waterSourceController = TextEditingController(
      text: widget.farm.waterSource,
    );
    _irrigationController = TextEditingController(
      text: widget.farm.irrigationMethod,
    );
    _soilTypeController = TextEditingController(text: widget.farm.soilType);
    _fertilizerController = TextEditingController(
      text: widget.farm.fertilizerProgram,
    );
    _pestControlController = TextEditingController(
      text: widget.farm.pestControl,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _sizeController.dispose();
    _waterSourceController.dispose();
    _irrigationController.dispose();
    _soilTypeController.dispose();
    _fertilizerController.dispose();
    _pestControlController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    final updatedData = {
      'farmName': _nameController.text,
      'location': _locationController.text,
      'size': double.tryParse(_sizeController.text) ?? 0.0,
      'waterSource': _waterSourceController.text,
      'irrigationMethod': _irrigationController.text,
      'soilType': _soilTypeController.text,
      'fertilizerProgram': _fertilizerController.text,
      'pestControl': _pestControlController.text,
    };

    try {
      await _farmService.updateFarm(widget.farmId, updatedData);
      if (mounted) {
        Navigator.pop(context); // Go back to details view
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Farm details updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating farm: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isNumber = false,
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
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE4E7E6), width: 1),
          ),
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: const TextStyle(fontSize: 16, color: Color(0xFF0D1814)),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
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
        title: const Text(
          'Edit Farm Details',
          style: TextStyle(
            color: Color(0xFF0D1814),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- General Details ---
                  _buildTextField(
                    label: 'Farm Name',
                    controller: _nameController,
                  ),

                  // Location
                  _buildTextField(
                    label: 'Location',
                    controller: _locationController,
                  ),

                  // Registration ID (Read-only usually, but let's keep it editable if requested, or maybe read-only?)
                  // Assuming user might want to edit it if they made a mistake.
                  // If it should be read-only, we can just display text.
                  // For now, I'll assume editable based on "edit farm details".
                  // Actually, registration ID is often fixed. But let's stick to the previous dialog fields.
                  // The previous dialog didn't have registration ID. I will omit it or make it read-only.
                  // Let's check the previous dialog... it didn't have registration ID.
                  // So I will skip it here too to match the previous edit capability.
                  _buildTextField(
                    label: 'Size in m²',
                    controller: _sizeController,
                    isNumber: true,
                  ),

                  // Date of Operation - usually picked via calendar.
                  // For simplicity in this "same design" request, I'll skip date picker implementation for now
                  // unless specifically asked, or just show it as text.
                  // The previous dialog didn't edit date. I'll stick to what was editable before.
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 30),

                  // --- Agronomic Details ---
                  _buildTextField(
                    label: 'Water Source',
                    controller: _waterSourceController,
                  ),
                  _buildTextField(
                    label: 'Irrigation Method',
                    controller: _irrigationController,
                  ),
                  _buildTextField(
                    label: 'Soil Type',
                    controller: _soilTypeController,
                  ),
                  _buildTextField(
                    label: 'Fertilizer Program',
                    controller: _fertilizerController,
                  ),
                  _buildTextField(
                    label: 'Pest Control',
                    controller: _pestControlController,
                  ),

                  // Save Button at the bottom
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF427662), // Muted Green
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Save Changes',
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
    );
  }
}
