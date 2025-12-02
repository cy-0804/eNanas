class HarvestScheduleModel {
  final String id;
  final String plotId;
  final String plotName;
  final String estimatedDate;
  final int daysUntil;
  final String estimatedYield;

  const HarvestScheduleModel({
    required this.id,
    required this.plotId,
    required this.plotName,
    required this.estimatedDate,
    required this.daysUntil,
    required this.estimatedYield,
    this.duration = '',
    this.status = 'Scheduled',
    this.actualHarvestDate,
    this.plantingDate,
  });

  final String duration;
  final String status;
  final String? actualHarvestDate;
  final String? plantingDate;
}
