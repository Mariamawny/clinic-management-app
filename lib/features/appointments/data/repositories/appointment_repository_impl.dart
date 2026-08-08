import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../models/appointment_model.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final FirebaseFirestore _firestore;

  AppointmentRepositoryImpl(this._firestore);

  @override
  Future<List<Appointment>> getAppointments() async {
    try {
      final snapshot = await _firestore.collection('appointments').get();
      return snapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments: $e');
    }
  }

  @override
  Future<void> addAppointment(Appointment appointment) async {
    try {
      final model = AppointmentModel(
        id: appointment.id,
        patientId: appointment.patientId,
        patientName: appointment.patientName,
        doctorId: appointment.doctorId,
        doctorName: appointment.doctorName,
        date: appointment.date,
        status: appointment.status,
        notes: appointment.notes,
      );
      await _firestore.collection('appointments').add(model.toFirestore());
    } catch (e) {
      throw Exception('Failed to add appointment: $e');
    }
  }

  @override
  Future<void> updateAppointment(Appointment appointment) async {
    try {
      final model = AppointmentModel(
        id: appointment.id,
        patientId: appointment.patientId,
        patientName: appointment.patientName,
        doctorId: appointment.doctorId,
        doctorName: appointment.doctorName,
        date: appointment.date,
        status: appointment.status,
        notes: appointment.notes,
      );
      await _firestore
          .collection('appointments')
          .doc(appointment.id)
          .update(model.toFirestore());
    } catch (e) {
      throw Exception('Failed to update appointment: $e');
    }
  }

  @override
  Future<void> deleteAppointment(String id) async {
    try {
      await _firestore.collection('appointments').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete appointment: $e');
    }
  }
}
