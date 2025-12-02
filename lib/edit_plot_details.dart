import 'package:flutter/material.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/models/plot_model.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPlotDetailsView extends StatefulWidget {
  final FarmModel farm;
  final PlotModel plot;

  const EditPlotDetailsView({
    super.key,
    required this.farm,
    required this.plot,
  });

  @override
  State<EditPlotDetailsView> createState() => _EditPlotDetailsViewState();
}

class _EditPlotDetailsViewState extends State<EditPlotDetailsView> {
  final _formKey = GlobalKey<FormState>();
  final FarmService _farmService = FarmService();

  // Controllers
  late TextEditingController _plotNameController;
  late TextEditingController _plotSizeController;
  late TextEditingController _varietyController;
  late TextEditingController _plantingDateController;
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _plotNameController = TextEditingController(text: widget.plot.name);
    _plotSizeController = TextEditingController(
      text: widget.plot.size.replaceAll(' m²', ''),
    );
    _varietyController = TextEditingController(text: widget.plot.variety);

    // Initialize date
    _plantingDateController = TextEditingController(text: 'Loading...');
    _fetchLatestPlantingDate();
  }

  Future<void> _fetchLatestPlantingDate() async {
    try {
      final snapshot = await _farmService.getLatestScheduleForPlot(
        widget.farm.id,
        widget.plot.id,
      );

      if (snapshot.docs.isNotEmpty) {
        // Client-side sorting
        final docs = snapshot.docs;
        docs.sort((a, b) {
          final dataA = a.data() as Map<String, dynamic>;
          final dataB = b.data() as Map<String, dynamic>;

          // Try to compare by plantingDate first
          final plantingA = dataA['plantingDate'];
          final plantingB = dataB['plantingDate'];

          if (plantingA != null && plantingB != null) {
            DateTime? dateA;
            DateTime? dateB;

            if (plantingA is Timestamp) dateA = plantingA.toDate();
            if (plantingB is Timestamp) dateB = plantingB.toDate();

            if (dateA != null && dateB != null) {
              return dateB.compareTo(dateA); // Descending
            }
          }

          // Fallback to estimatedDate
          final estimatedA = dataA['estimatedDate'];
          final estimatedB = dataB['estimatedDate'];

          if (estimatedA is Timestamp && estimatedB is Timestamp) {
            return estimatedB.toDate().compareTo(estimatedA.toDate());
          }

          return 0;
        });

        final data = docs.first.data() as Map<String, dynamic>;

        dynamic plantingDateVal = data['plantingDate'];
        if (plantingDateVal != null) {
          if (plantingDateVal is Timestamp) {
            final date = plantingDateVal.toDate();
            setState(() {
              _plantingDateController.text =
                  "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
            });
            return;
          } else if (plantingDateVal is String) {
            // Try to parse string
            try {
              setState(() {
                _plantingDateController.text = plantingDateVal;
              });
              return;
            } catch (e) {
              // ignore
            }
          }
        }

        setState(() {
          _plantingDateController.text = "No Data";
        });
      } else {
        setState(() {
          _plantingDateController.text = "No Data";
        });
      }
    } catch (e) {
      print("Error fetching latest schedule: $e");
      setState(() {
        _plantingDateController.text = "No Data";
      });
    }
  }

  @override
  void dispose() {
    _plotNameController.dispose();
    _plotSizeController.dispose();
    _varietyController.dispose();
    _plantingDateController.dispose();
    super.dispose();
  }

  // Date Picker
  Future<void> _selectPlantingDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF427662), // Green header
              onPrimary: Colors.white,
              onSurface: Color(0xFF0D1814),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _plantingDateController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _updatePlot() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'name': _plotNameController.text,
        'size': double.tryParse(_plotSizeController.text) ?? 0,
        'variety': _varietyController.text,
        // Assuming createdAt is used as planting date for now, or add a new field
        if (_selectedDate != null)
          'createdAt': Timestamp.fromDate(_selectedDate!),
      };

      await _farmService.updatePlot(widget.farm.id, widget.plot.id, data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plot Updated Successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating plot: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Editable Plot Fields
  Widget _buildEditField({
    required String label,
    required TextEditingController controller,
    String? suffixText,
    IconData? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE4E7E6)),
            ),
            suffixText: suffixText,
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, color: Colors.grey)
                : null,
          ),
          style: const TextStyle(fontSize: 16, color: Color(0xFF0D1814)),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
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
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------------- FARM INFO HEADER ----------------
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.farm.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),

                  // ---------------- TABS ----------------

                  // ---------------- EDIT PLOT DETAILS FORM ----------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            "Edit Plot Details",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D1814),
                            ),
                          ),
                        ),
                        const Divider(height: 30),

                        _buildEditField(
                          label: 'Plot Name',
                          controller: _plotNameController,
                        ),
                        _buildEditField(
                          label: 'Plot Size in m²',
                          controller: _plotSizeController,
                          keyboardType: TextInputType.number,
                        ),
                        _buildEditField(
                          label: 'Pineapple Variety',
                          controller: _varietyController,
                        ),

                        // Date Picker
                        _buildEditField(
                          label: 'Last Planting Date',
                          controller: _plantingDateController,
                          suffixIcon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: () => _selectPlantingDate(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ---------------- BOTTOM BUTTONS ----------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _updatePlot,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF427662),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Update",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: const BorderSide(color: Color(0xFFE4E7E6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Back",
                        style: TextStyle(
                          color: Color(0xFF0D1814),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
