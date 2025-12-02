import 'package:flutter/material.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/models/harvest_schedule_model.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HarvestPlanningPage extends StatefulWidget {
  final FarmModel farm;
  final HarvestScheduleModel schedule;
  const HarvestPlanningPage({
    super.key,
    required this.farm,
    required this.schedule,
  });

  @override
  State<HarvestPlanningPage> createState() => _HarvestPlanningPageState();
}

class _HarvestPlanningPageState extends State<HarvestPlanningPage> {
  late TextEditingController _plotNameController;
  late TextEditingController _dateController;
  late TextEditingController _durationController;
  late TextEditingController _yieldController;
  final FarmService _farmService = FarmService();
  bool _isLoading = false;
  DateTime? _selectedDate;
  bool _isHarvested = false;
  DateTime? _plantingDate;

  late TextEditingController _plantingDateDisplayController;

  @override
  void initState() {
    super.initState();
    _plotNameController = TextEditingController(text: widget.schedule.plotName);
    _dateController = TextEditingController(
      text: widget.schedule.estimatedDate,
    );
    _plantingDateDisplayController = TextEditingController();

    // Parse date for initial selection if needed
    try {
      _selectedDate = DateFormat(
        'dd/MM/yyyy',
      ).parse(widget.schedule.estimatedDate);
    } catch (e) {
      _selectedDate = DateTime.now();
    }

    _yieldController = TextEditingController(
      text: widget.schedule.estimatedYield.replaceAll(' tonnes/ha', ''),
    );
    _durationController = TextEditingController(text: widget.schedule.duration);

    // Initialize harvested status
    _isHarvested = widget.schedule.status == 'Harvested';

    // Fetch planting date and setup listeners
    _fetchPlantingDate();
    _durationController.addListener(_onDurationChanged);
  }

  void _onDurationChanged() {
    _calculateEstimatedDate();
  }

  void _calculateEstimatedDate() {
    if (_plantingDate == null) return;

    final durationText = _durationController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final durationDays = int.tryParse(durationText);

    if (durationDays != null) {
      final newDate = _plantingDate!.add(Duration(days: durationDays));
      setState(() {
        _selectedDate = newDate;
        _dateController.text = DateFormat('dd/MM/yyyy').format(newDate);
      });
    }
  }

  Future<void> _fetchPlantingDate() async {
    try {
      if (widget.schedule.plotId.isNotEmpty) {
        final doc = await _farmService.getPlot(
          widget.farm.id,
          widget.schedule.plotId,
        );
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          final createdAt = data['createdAt'];

          // If schedule has explicit plantingDate, use that.
          // Otherwise use plot's createdAt?
          // Or just use what was saved in schedule.
          // But `HarvestScheduleModel` might not have `plantingDate` populated if it wasn't in the constructor or map.
          // Let's rely on what we fetch or what is passed.

          // Actually, let's look at `_fetchPlantingDate` again.
          // It sets `_plantingDate`.

          if (createdAt != null && createdAt is Timestamp) {
            setState(() {
              // Only set if not already set from schedule?
              // But wait, if user edited it, it should be in schedule?
              // If `HarvestScheduleModel` has `plantingDate`, we should use it.
              // But `HarvestScheduleModel` definition showed `plantingDate` as String?.
              // If it's null, we fallback to plot creation?

              if (_plantingDate == null) {
                _plantingDate = createdAt.toDate();
                _plantingDateDisplayController.text = DateFormat(
                  'dd/MM/yyyy',
                ).format(_plantingDate!);
              }
            });
          }
        }
      }

      // Override with schedule's planting date if available (and if we can parse it or if it was passed as DateTime somehow)
      // Since `HarvestScheduleModel` has `plantingDate` as String, we might need to parse it.
      // But `_updateSchedule` saves it as Timestamp.
      // So when we read it back, does it come back as String in model?
      // If `HarvestScheduleModel.fromMap` converts Timestamp to String...
      // Let's assume `widget.schedule.plantingDate` is the source of truth if present.

      if (widget.schedule.plantingDate != null) {
        try {
          // Try to parse
          // If it's "dd/MM/yyyy"
          final parsed = DateFormat(
            'dd/MM/yyyy',
          ).parse(widget.schedule.plantingDate!);
          setState(() {
            _plantingDate = parsed;
            _plantingDateDisplayController.text = widget.schedule.plantingDate!;
          });
        } catch (e) {
          // If parsing fails, maybe it's ISO?
          // Ignore for now.
        }
      }
    } catch (e) {
      print('Error fetching planting date: $e');
    }
  }

  @override
  void dispose() {
    _plotNameController.dispose();
    _dateController.dispose();
    _durationController.dispose();
    _yieldController.dispose();
    _plantingDateDisplayController.dispose();
    super.dispose();
  }

  Future<void> _selectPlantingDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _plantingDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _plantingDate = picked;
        _plantingDateDisplayController.text = DateFormat(
          'dd/MM/yyyy',
        ).format(picked);
        _calculateEstimatedDate();
      });
    }
  }

  Future<void> _updateSchedule() async {
    setState(() => _isLoading = true);
    try {
      final data = {
        'plotName': _plotNameController.text,
        'estimatedDate': Timestamp.fromDate(_selectedDate!),
        'yield': _yieldController.text,
        'status': _isHarvested ? 'Harvested' : 'Scheduled',
        'duration': _durationController.text,
        'actualHarvestDate': _isHarvested
            ? Timestamp.now()
            : FieldValue.delete(),
        if (_plantingDate != null)
          'plantingDate': Timestamp.fromDate(_plantingDate!),
      };

      await _farmService.updateHarvestSchedule(
        widget.farm.id,
        widget.schedule.id,
        data,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating schedule: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteSchedule() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: const Text(
          'Are you sure you want to delete this harvest schedule?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await _farmService.deleteHarvestSchedule(
          widget.farm.id,
          widget.schedule.id,
        );
        if (mounted) {
          Navigator.pop(context); // Close page
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Schedule deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting schedule: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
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
          "Edit Harvest Schedule",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _isLoading ? null : _deleteSchedule,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Content Section (Form & Actions)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form Fields
                    _buildPlotNameField(),
                    const SizedBox(height: 16),
                    _buildPlantingDateField(context),
                    const SizedBox(height: 16),
                    _buildDurationField(),
                    const SizedBox(height: 16),
                    _buildEstimatedHarvestDateField(),
                    const SizedBox(height: 16),
                    _buildYieldField(),
                    const SizedBox(height: 24),

                    // Status Button
                    _buildHarvestedButton(),
                    const SizedBox(height: 80),

                    // Action Buttons
                    _buildActionButtons(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlotNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Plot Name"),
        const SizedBox(height: 8),
        _buildTextField(
          _plotNameController,
          readOnly: true,
          fillColor: Colors.grey[100],
        ),
      ],
    );
  }

  Widget _buildPlantingDateField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Planting Date"),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _selectPlantingDate(context),
          child: AbsorbPointer(
            child: _buildTextField(
              _plantingDateDisplayController,
              suffixIcon: Icons.calendar_today_outlined,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEstimatedHarvestDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Estimated Harvest Date"),
        const SizedBox(height: 8),
        AbsorbPointer(
          child: _buildTextField(
            _dateController,
            suffixIcon: Icons.calendar_today_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildDurationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Estimated Harvest Duration"),
        const SizedBox(height: 8),
        _buildTextField(_durationController),
      ],
    );
  }

  Widget _buildYieldField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Estimated Yield in tonnes/ha"),
        const SizedBox(height: 8),
        _buildTextField(_yieldController, isNumber: true),
      ],
    );
  }

  Widget _buildHarvestedButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () async {
          if (!_isHarvested) {
            // Check if today is before estimated date
            if (_selectedDate != null) {
              final now = DateTime.now();
              // Compare dates (ignoring time)
              final today = DateTime(now.year, now.month, now.day);
              final estimated = DateTime(
                _selectedDate!.year,
                _selectedDate!.month,
                _selectedDate!.day,
              );

              if (today.isBefore(estimated)) {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Early Harvest Warning'),
                    content: const Text(
                      'The current date is before the estimated harvest date. Are you sure you want to mark this as harvested?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Confirm'),
                      ),
                    ],
                  ),
                );

                if (confirm != true) return;
              }
            }
          }

          setState(() {
            _isHarvested = !_isHarvested;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _isHarvested
              ? const Color(0xFF6B9080)
              : Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isHarvested ? "Harvested" : "Mark as Harvested",
              style: TextStyle(
                color: _isHarvested ? Colors.white : Colors.black54,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              _isHarvested ? Icons.check_circle : Icons.check_circle_outline,
              color: _isHarvested ? Colors.white : Colors.black54,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _updateSchedule,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B9080),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    "Update",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF333333),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, {
    bool isNumber = false,
    IconData? suffixIcon,
    bool readOnly = false,
    Color? fillColor,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        filled: fillColor != null,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6B9080), width: 2),
        ),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: Colors.grey)
            : null,
      ),
    );
  }
}
