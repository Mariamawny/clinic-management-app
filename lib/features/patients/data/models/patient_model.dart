class PatientModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final DateTime dateOfBirth;
  final DateTime? lastVisit;
  final String gender;
  final List<String> medicalHistory;

  PatientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.dateOfBirth,
    this.lastVisit,
    required this.gender,
    required this.medicalHistory,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      lastVisit: json['lastVisit'] != null ? DateTime.parse(json['lastVisit']) : null,
      gender: json['gender'] ?? 'Unknown',
      medicalHistory: List<String>.from(json['medicalHistory'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'lastVisit': lastVisit?.toIso8601String(),
      'gender': gender,
      'medicalHistory': medicalHistory,
    };
  }
}
