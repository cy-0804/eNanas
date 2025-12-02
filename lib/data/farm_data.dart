import 'dart:io';

class FarmData {
  // Step 1
  String? farmName;
  String? location;
  String? registrationId;
  double? size;
  DateTime? dateOfOperation;
  File? imageFile;

  // Step 2
  String? waterSource;
  String? irrigationMethod;
  String? soilType;
  String? fertilizerProgram;
  String? pestControl;

  // Step 3
  List<Map<String, dynamic>>? plots;

  FarmData({
    this.farmName,
    this.location,
    this.registrationId,
    this.size,
    this.dateOfOperation,
    this.imageFile,
    this.waterSource,
    this.irrigationMethod,
    this.soilType,
    this.fertilizerProgram,
    this.pestControl,
    this.plots,
  });

  @override
  String toString() {
    return 'FarmData(farmName: $farmName, location: $location, registrationId: $registrationId, size: $size, dateOfOperation: $dateOfOperation, imageFile: $imageFile, waterSource: $waterSource, irrigationMethod: $irrigationMethod, soilType: $soilType, fertilizerProgram: $fertilizerProgram, pestControl: $pestControl, plots: $plots)';
  }
}
