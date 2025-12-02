import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enanas/models/farm_model.dart';
import 'package:enanas/services/farm_service.dart';

class NewHarvestSchedulePage extends StatefulWidget {
  final FarmModel farm;

  const NewHarvestSchedulePage({super.key, required this.farm});

  @override
  State<NewHarvestSchedulePage> createState() => _NewHarvestSchedulePageState();
}

class _NewHarvestSchedulePageState extends State<NewHarvestSchedulePage> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _yieldController = TextEditingController();
  final TextEditingController _plantingDateController = TextEditingController();
  final FarmService _farmService = FarmService();

  String? _selectedPlotId;
  String? _selectedPlotName;
  List<Map<String, dynamic>> _plotOptions = [];
  bool _isLoading = false;
  DateTime? _selectedDate; // This is Estimated Harvest Date
  DateTime? _plantingDate; // From selected plot or user input

  @override
  void initState() {
    super.initState();
    _fetchPlots();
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
      final newHarvestDate = _plantingDate!.add(Duration(days: durationDays));
      setState(() {
        _selectedDate = newHarvestDate;
        _dateController.text =
            "${newHarvestDate.day.toString().padLeft(2, '0')}/${newHarvestDate.month.toString().padLeft(2, '0')}/${newHarvestDate.year}";
      });
    }
  }

  Future<void> _fetchPlots() async {
    try {
      final snapshot = await _farmService.getPlots(widget.farm.id).first;
      setState(() {
        _plotOptions = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'id': doc.id,
            'name': data['name'] ?? 'Unnamed Plot',
            'createdAt': data['createdAt'], // Fetch planting date
          };
        }).toList();
      });
    } catch (e) {
      print('Error fetching plots: $e');
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _durationController.removeListener(_onDurationChanged);
    _durationController.dispose();
    _yieldController.dispose();
    _plantingDateController.dispose();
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
        _plantingDateController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
        _calculateEstimatedDate();
      });
    }
  }

  Future<void> _saveSchedule() async {
    if (_selectedPlotId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a plot')));
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a date')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'plotId': _selectedPlotId,
        'plotName': _selectedPlotName,
        'estimatedDate': Timestamp.fromDate(_selectedDate!),
        'duration': _durationController.text,
        'yield': _yieldController.text,
        'status': 'scheduled',
        'plantingDate': _plantingDate != null
            ? Timestamp.fromDate(_plantingDate!)
            : null,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _farmService.addHarvestSchedule(widget.farm.id, data);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Harvest schedule added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding schedule: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),

                // Plot Name Dropdown
                _buildPlotDropdown(),
                const SizedBox(height: 16),

                // Planting Date
                _buildPlantingDateField(context),
                const SizedBox(height: 16),

                // Estimated Harvest Duration
                _buildDurationField(),
                const SizedBox(height: 16),

                // Estimated Harvest Date
                _buildEstimatedHarvestDateField(),
                const SizedBox(height: 16),

                // Estimated Yield
                _buildYieldField(),
                const SizedBox(height: 40),

                // Action Buttons
                _buildActionButtons(context),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            "Add Harvest Schedule",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Enter details below to insert new harvest schedule.",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildPlotDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Plot Name"),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPlotId,
              isExpanded: true,
              hint: const Text("Select Plot"),
              items: _plotOptions.map((plot) {
                return DropdownMenuItem<String>(
                  value: plot['id'],
                  child: Text(plot['name']),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedPlotId = newValue;
                  final selectedPlot = _plotOptions.firstWhere(
                    (element) => element['id'] == newValue,
                  );
                  _selectedPlotName = selectedPlot['name'];

                  // Set Planting Date
                  final timestamp = selectedPlot['createdAt'];
                  if (timestamp != null && timestamp is Timestamp) {
                    _plantingDate = timestamp.toDate();
                    _plantingDateController.text =
                        "${_plantingDate!.day.toString().padLeft(2, '0')}/${_plantingDate!.month.toString().padLeft(2, '0')}/${_plantingDate!.year}";
                  } else {
                    _plantingDate = null;
                    _plantingDateController.clear();
                  }

                  _calculateEstimatedDate();
                });
              },
            ),
          ),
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
              _plantingDateController,
              suffixIcon: Icons.calendar_today_outlined,
              hintText: "Select Planting Date",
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
            hintText: "Calculated automatically",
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
        _buildTextField(_durationController, hintText: "ex: 50 days"),
      ],
    );
  }

  Widget _buildYieldField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Estimated Yield in tonnes/ha"),
        const SizedBox(height: 8),
        _buildTextField(_yieldController, hintText: "ex: 80", isNumber: true),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveSchedule,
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
                    "Done",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Back",
              style: TextStyle(
                color: Colors.black,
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
    String? hintText,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400]),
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
