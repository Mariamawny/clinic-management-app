import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalRecordModel {
  final String id;
  final String patientId;
  final String patientName;
  final DateTime date;
  final String diagnosis;
  final List<String> symptoms;
  final String treatmentPlan;
  final List<String> prescriptions;
  final String? aiSummary; // Clinical AI Summary
  final List<String>? aiInsights; // AI Clinical insights

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.date,
    required this.diagnosis,
    required this.symptoms,
    required this.treatmentPlan,
    required this.prescriptions,
    this.aiSummary,
    this.aiInsights,
  });

  factory MedicalRecordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicalRecordModel(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      diagnosis: data['diagnosis'] ?? '',
      symptoms: List<String>.from(data['symptoms'] ?? []),
      treatmentPlan: data['treatmentPlan'] ?? '',
      prescriptions: List<String>.from(data['prescriptions'] ?? []),
      aiSummary: data['aiSummary'],
      aiInsights: data['aiInsights'] != null ? List<String>.from(data['aiInsights']) : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'date': Timestamp.fromDate(date),
      'diagnosis': diagnosis,
      'symptoms': symptoms,
      'treatmentPlan': treatmentPlan,
      'prescriptions': prescriptions,
      'aiSummary': aiSummary,
      'aiInsights': aiInsights,
    };
  }
}
