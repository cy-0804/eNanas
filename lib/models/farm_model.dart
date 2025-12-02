import 'package:flutter/material.dart';

class FarmModel {
  final String id;
  final String name;
  final String location;
  final String registrationId;
  final String sizeSqM;
  final DateTime dateOfOperation;
  final String waterSource;
  final String irrigationMethod;
  final String soilType;
  final String fertilizerProgram;
  final String pestControl;
  final String imageUrl;

  FarmModel({
    required this.id,
    required this.name,
    required this.location,
    required this.registrationId,
    required this.sizeSqM,
    required this.dateOfOperation,
    required this.waterSource,
    required this.irrigationMethod,
    required this.soilType,
    required this.fertilizerProgram,
    required this.pestControl,
    required this.imageUrl,
  });

  String get operationDateString =>
      '${dateOfOperation.day.toString().padLeft(2, '0')}/${dateOfOperation.month.toString().padLeft(2, '0')}/${dateOfOperation.year}';
}
