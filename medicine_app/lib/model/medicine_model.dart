import 'package:flutter/material.dart';

class MedicineModel {
  final int? id;
  final String medicineName;
  final String dose;
  final TimeOfDay time;
  final List<String> repeatDays;
  final DateTime createdAt;

  MedicineModel({
    this.id,
    required this.medicineName,
    required this.dose,
    required this.time,
    required this.repeatDays,
    required this.createdAt,
  });

  /// Convert model to Map (for DB)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineName': medicineName,
      'dose': dose,
      'hour': time.hour,
      'minute': time.minute,
      'repeatDays': repeatDays.join(','), // ✅ FIX
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create model from Map
  factory MedicineModel.fromMap(Map<String, dynamic> map) {
  List<String> repeatDaysList;

  if (map['repeatDays'] is String) {
    // Case: "Mon,Tue,Wed"
    repeatDaysList = (map['repeatDays'] as String).split(',');
  } else if (map['repeatDays'] is List) {
    // Case: List<dynamic> from JSON or older inserts
    repeatDaysList = List<String>.from(map['repeatDays']);
  } else {
    // Fallback: empty list
    repeatDaysList = [];
  }

  return MedicineModel(
    id: map['id'],
    medicineName: map['medicineName'] ?? '',
    dose: map['dose'] ?? '',
    time: TimeOfDay(
      hour: map['hour'] ?? 0,
      minute: map['minute'] ?? 0,
    ),
    repeatDays: repeatDaysList,
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );
}

}
