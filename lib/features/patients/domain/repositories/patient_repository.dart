import '../../data/models/patient_model.dart';
import '../../data/models/medical_record_model.dart';

abstract class PatientRepository {
  Future<List<PatientModel>> getPatients();
  Future<void> addPatient(PatientModel patient);
  Future<void> updatePatient(PatientModel patient);
  Future<void> deletePatient(String id);
  Future<List<MedicalRecordModel>> getMedicalRecords(String patientId);
  Future<void> addMedicalRecord(MedicalRecordModel record);
}
