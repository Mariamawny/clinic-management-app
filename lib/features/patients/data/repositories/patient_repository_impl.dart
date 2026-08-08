import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/patient_repository.dart';
import '../models/patient_model.dart';
import '../models/medical_record_model.dart';

class PatientRepositoryImpl implements PatientRepository {
  final FirebaseFirestore _firestore;

  // Local fallback cache in case Firestore is unavailable / offline / throws errors
  static final List<PatientModel> _localPatients = [
    PatientModel(
      id: '1',
      name: 'أحمد محمود',
      phone: '+966500000001',
      email: 'ahmed@example.com',
      dateOfBirth: DateTime(1990, 5, 12),
      gender: 'ذكر',
      medicalHistory: ['حساسية بنسلين', 'ارتفاع ضغط الدم'],
      lastVisit: DateTime.now().subtract(const Duration(days: 5)),
    ),
    PatientModel(
      id: '2',
      name: 'سارة خالد',
      phone: '+966500000002',
      email: 'sara@example.com',
      dateOfBirth: DateTime(1985, 10, 22),
      gender: 'أنثى',
      medicalHistory: ['سكري من النوع الثاني'],
      lastVisit: DateTime.now().subtract(const Duration(days: 12)),
    ),
    PatientModel(
      id: '3',
      name: 'محمد العتيبي',
      phone: '+966500000003',
      email: 'mohammed@example.com',
      dateOfBirth: DateTime(1978, 1, 15),
      gender: 'ذكر',
      medicalHistory: ['ربو شعبى'],
      lastVisit: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  static final List<MedicalRecordModel> _localMedicalRecords = [
    MedicalRecordModel(
      id: 'rec_1',
      patientId: '1',
      patientName: 'أحمد محمود',
      date: DateTime.now().subtract(const Duration(days: 5)),
      diagnosis: 'نزلة برد حادة (Acute Influenza)',
      symptoms: ['صداع', 'حمى', 'سعال جاف'],
      treatmentPlan: 'الراحة التامة وتناول السوائل الدافئة والباراسيتامول عند الحاجة.',
      prescriptions: ['Paracetamol 500mg', 'C-Vitamin Syrup'],
      aiSummary: 'Patient presented with common influenza symptoms. Advised symptomatic treatment and rest.',
      aiInsights: ['Monitor temperature.', 'Ensure adequate hydration.'],
    ),
  ];

  PatientRepositoryImpl(this._firestore);

  @override
  Future<List<PatientModel>> getPatients() async {
    try {
      final snapshot = await _firestore.collection('patients').get();
      if (snapshot.docs.isEmpty) {
        // If Firestore runs but is empty, initialize with some dummy data for demo, or return empty list.
        // For a seamless demo, let's return local mock patients.
        return _localPatients;
      }
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return PatientModel.fromJson(data);
      }).toList();
    } catch (e) {
      // Offline / Unconfigured fallback
      return _localPatients;
    }
  }

  @override
  Future<void> addPatient(PatientModel patient) async {
    try {
      await _firestore.collection('patients').doc(patient.id).set(patient.toJson());
      // Keep local in sync
      if (!_localPatients.any((p) => p.id == patient.id)) {
        _localPatients.add(patient);
      }
    } catch (e) {
      // Fallback
      if (!_localPatients.any((p) => p.id == patient.id)) {
        _localPatients.add(patient);
      }
    }
  }

  @override
  Future<void> updatePatient(PatientModel patient) async {
    try {
      await _firestore.collection('patients').doc(patient.id).update(patient.toJson());
      final index = _localPatients.indexWhere((p) => p.id == patient.id);
      if (index != -1) {
        _localPatients[index] = patient;
      }
    } catch (e) {
      final index = _localPatients.indexWhere((p) => p.id == patient.id);
      if (index != -1) {
        _localPatients[index] = patient;
      }
    }
  }

  @override
  Future<void> deletePatient(String id) async {
    try {
      await _firestore.collection('patients').doc(id).delete();
      _localPatients.removeWhere((p) => p.id == id);
    } catch (e) {
      _localPatients.removeWhere((p) => p.id == id);
    }
  }

  @override
  Future<List<MedicalRecordModel>> getMedicalRecords(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection('medical_records')
          .where('patientId', isEqualTo: patientId)
          .get();
      if (snapshot.docs.isEmpty) {
        return _localMedicalRecords.where((r) => r.patientId == patientId).toList();
      }
      return snapshot.docs.map((doc) => MedicalRecordModel.fromFirestore(doc)).toList();
    } catch (e) {
      return _localMedicalRecords.where((r) => r.patientId == patientId).toList();
    }
  }

  @override
  Future<void> addMedicalRecord(MedicalRecordModel record) async {
    try {
      await _firestore.collection('medical_records').add(record.toFirestore());
      _localMedicalRecords.add(record);
    } catch (e) {
      _localMedicalRecords.add(record);
    }
  }
}
