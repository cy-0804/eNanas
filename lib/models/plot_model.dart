import 'package:cloud_firestore/cloud_firestore.dart';

class PlotModel {
  final String id;
  final String name;
  final String size;
  final String variety;
  final String status;
  final DateTime? createdAt;

  PlotModel({
    required this.id,
    required this.name,
    required this.size,
    required this.variety,
    this.status = 'Active',
    this.createdAt,
  });

  factory PlotModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlotModel(
      id: doc.id,
      name: data['name'] ?? '',
      size: (data['size'] ?? 0).toString(),
      variety: data['variety'] ?? '',
      status: data['status'] ?? 'Active',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'size': double.tryParse(size) ?? 0,
      'variety': variety,
      'status': status,
    };
  }
}
