import 'package:flutter/material.dart';
import 'package:enanas/farm_setup3.dart';
import 'package:enanas/data/farm_data.dart';

class FarmSetup2Page extends StatefulWidget {
  final FarmData farmData;

  const FarmSetup2Page({super.key, required this.farmData});

  @override
  State<FarmSetup2Page> createState() => _FarmSetup2PageState();
}

class _FarmSetup2PageState extends State<FarmSetup2Page> {
  bool _isLoading = false;

  // Controllers for dropdowns (using Strings for now)
  String? _selectedWaterSource;
  String? _selectedIrrigationMethod;
  String? _selectedSoilType;
  String? _selectedFertilizerProgram;
  String? _selectedPestControl;

  // Dummy data for dropdowns
  final List<String> _waterSources = [
    'Well',
    'River',
    'Rainwater',
    'Municipal',
  ];
  final List<String> _irrigationMethods = [
    'Drip',
    'Sprinkler',
    'Flood',
    'Manual',
  ];
  final List<String> _soilTypes = ['Clay', 'Sandy', 'Loam', 'Peat'];
  final List<String> _fertilizerPrograms = ['Organic', 'Chemical', 'Mixed'];
  final List<String> _pestControls = ['Biological', 'Chemical', 'Integrated'];

  Future<void> _handleContinue() async {
    // Validation
    if (_selectedWaterSource == null ||
        _selectedIrrigationMethod == null ||
        _selectedSoilType == null ||
        _selectedFertilizerProgram == null ||
        _selectedPestControl == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select all fields')));
      return;
    }

    // Update FarmData with Step 2 data
    widget.farmData.waterSource = _selectedWaterSource;
    widget.farmData.irrigationMethod = _selectedIrrigationMethod;
    widget.farmData.soilType = _selectedSoilType;
    widget.farmData.fertilizerProgram = _selectedFertilizerProgram;
    widget.farmData.pestControl = _selectedPestControl;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FarmSetup3Page(farmData: widget.farmData),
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Infrastructure and Resources',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF67B084), // Completed step
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF67B084), // Current step (active)
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6), // Future step
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Enter your farm's infrastructure below.",
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                    ),
                    const SizedBox(height: 24),

                    _buildDropdownField(
                      label: 'Water Source',
                      value: _selectedWaterSource,
                      items: _waterSources,
                      onChanged: (value) =>
                          setState(() => _selectedWaterSource = value),
                    ),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      label: 'Irrigation Method',
                      value: _selectedIrrigationMethod,
                      items: _irrigationMethods,
                      onChanged: (value) =>
                          setState(() => _selectedIrrigationMethod = value),
                    ),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      label: 'Soil Type',
                      value: _selectedSoilType,
                      items: _soilTypes,
                      onChanged: (value) =>
                          setState(() => _selectedSoilType = value),
                    ),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      label: 'Fertilizer Program',
                      value: _selectedFertilizerProgram,
                      items: _fertilizerPrograms,
                      onChanged: (value) =>
                          setState(() => _selectedFertilizerProgram = value),
                    ),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      label: 'Pest Control',
                      value: _selectedPestControl,
                      items: _pestControls,
                      onChanged: (value) =>
                          setState(() => _selectedPestControl = value),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Continue Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF608875,
                    ), // Muted green from image
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF6B7280),
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF111827),
                    ),
                  ),
                );
              }).toList(),
              onChanged: _isLoading ? null : onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
