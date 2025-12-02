import 'package:flutter/material.dart';
import 'package:enanas/services/farm_service.dart';
import 'package:enanas/main_screen.dart';
import 'package:enanas/data/farm_data.dart';

class FarmSetup3Page extends StatefulWidget {
  final FarmData farmData;

  const FarmSetup3Page({super.key, required this.farmData});

  @override
  State<FarmSetup3Page> createState() => _FarmSetup3PageState();
}

class _FarmSetup3PageState extends State<FarmSetup3Page> {
  final FarmService _farmService = FarmService();
  bool _isLoading = false;

  // List to store plot data. Initialized with one empty plot.
  final List<Map<String, TextEditingController>> _plotControllers = [
    {
      'name': TextEditingController(),
      'size': TextEditingController(),
      'variety': TextEditingController(),
    },
  ];

  @override
  void dispose() {
    for (var plot in _plotControllers) {
      plot['name']?.dispose();
      plot['size']?.dispose();
      plot['variety']?.dispose();
    }
    super.dispose();
  }

  void _addPlot() {
    setState(() {
      _plotControllers.add({
        'name': TextEditingController(),
        'size': TextEditingController(),
        'variety': TextEditingController(),
      });
    });
  }

  void _removePlot(int index) {
    if (_plotControllers.length > 1) {
      setState(() {
        final removed = _plotControllers.removeAt(index);
        removed['name']?.dispose();
        removed['size']?.dispose();
        removed['variety']?.dispose();
      });
    }
  }

  Future<void> _handleContinue() async {
    // Validate all plots
    for (var plot in _plotControllers) {
      if (plot['name']!.text.isEmpty ||
          plot['size']!.text.isEmpty ||
          plot['variety']!.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill in all fields for all plots'),
          ),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare data for backend
      final List<Map<String, dynamic>> plotsData = _plotControllers.map((plot) {
        return {
          'name': plot['name']!.text.trim(),
          'size': double.tryParse(plot['size']!.text.trim()) ?? 0.0,
          'variety': plot['variety']!.text.trim(),
        };
      }).toList();

      // Update FarmData with Step 3 data
      widget.farmData.plots = plotsData;

      // Save complete farm setup
      await _farmService.saveCompleteFarmSetup(widget.farmData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Farm setup completed successfully!')),
        );

        // Navigate to Main Screen and remove all previous routes
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(e.toString().replaceAll('Exception: ', '')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Plot Segmentation',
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
                      "Set up individual plot information within your farm.",
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                    ),
                    const SizedBox(height: 24),

                    // Dynamic Plot Forms
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _plotControllers.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 24),
                      itemBuilder: (context, index) {
                        return _buildPlotForm(index);
                      },
                    ),

                    const SizedBox(height: 24),

                    // Add More Plots Button
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            "Have more plots in your farm? Click the button below to add more.",
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: _addPlot,
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE5E7EB),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  "Add more plots",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF4B5563),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
                          'Save',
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

  Widget _buildPlotForm(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Plot ${index + 1}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _removePlot(index),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        _buildTextField(
          label: "Plot Name",
          placeholder: "ex: Plot A-South",
          controller: _plotControllers[index]['name']!,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: "Plot Size in m²",
          placeholder: "ex: 1000",
          controller: _plotControllers[index]['size']!,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: "Default Pineapple Variety",
          placeholder: "ex: Josapine",
          controller: _plotControllers[index]['variety']!,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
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
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
