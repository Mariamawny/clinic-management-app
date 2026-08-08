import 'package:cloud_firestore/cloud_firestore.dart';

class InvoiceModel {
  final String id;
  final String patientName;
  final DateTime date;
  final double totalAmount;
  final double paidAmount;
  final String status; // 'Paid', 'Pending', 'Overdue'
  final String description;

  InvoiceModel({
    required this.id,
    required this.patientName,
    required this.date,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.description,
  });

  double get dueAmount => totalAmount - paidAmount;

  factory InvoiceModel.fromJson(Map<String, dynamic> json, String documentId) {
    return InvoiceModel(
      id: documentId,
      patientName: json['patientName'] ?? '',
      date: json['date'] != null
          ? (json['date'] is Timestamp
              ? (json['date'] as Timestamp).toDate()
              : DateTime.parse(json['date']))
          : DateTime.now(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'Pending',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patientName': patientName,
      'date': Timestamp.fromDate(date),
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'status': status,
      'description': description,
    };
  }
}
