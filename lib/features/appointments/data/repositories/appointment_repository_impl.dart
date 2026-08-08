import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../models/appointment_model.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final FirebaseFirestore _firestore;

  // Local static fallback cache
  static final List<Appointment> _localAppointments = [
    Appointment(
      id: 'app_1',
      patientId: '1',
      patientName: 'أحمد محمود',
      doctorId: 'doc_1',
      doctorName: 'د. خالد عبد العزيز',
      date: DateTime.now().add(const Duration(hours: 3)),
      status: 'Scheduled',
      notes: 'متابعة دورية لضغط الدم ومراجعة التحاليل.',
    ),
    Appointment(
      id: 'app_2',
      patientId: '2',
      patientName: 'سارة خالد',
      doctorId: 'doc_2',
      doctorName: 'د. ليلى الحربي',
      date: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      status: 'Completed',
      notes: 'استشارة بخصوص مرض السكري وضبط جرعة الأنسولين.',
    ),
    Appointment(
      id: 'app_3',
      patientId: '3',
      patientName: 'محمد العتيبي',
      doctorId: 'doc_1',
      doctorName: 'د. خالد عبد العزيز',
      date: DateTime.now().add(const Duration(days: 1)),
      status: 'Scheduled',
      notes: 'فحص دوري لمريض الربو الشعبي.',
    ),
  ];

  AppointmentRepositoryImpl(this._firestore);

  @override
  Future<List<Appointment>> getAppointments() async {
    try {
      final snapshot = await _firestore.collection('appointments').get();
      if (snapshot.docs.isEmpty) {
        return _localAppointments;
      }
      return snapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      // Offline fallback
      return _localAppointments;
    }
  }

  @override
  Future<void> addAppointment(Appointment appointment) async {
    try {
      final model = AppointmentModel(
        id: appointment.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : appointment.id,
        patientId: appointment.patientId,
        patientName: appointment.patientName,
        doctorId: appointment.doctorId,
        doctorName: appointment.doctorName,
        date: appointment.date,
        status: appointment.status,
        notes: appointment.notes,
      );
      await _firestore.collection('appointments').add(model.toFirestore());
      _localAppointments.add(model);
    } catch (e) {
      // Local fallback
      _localAppointments.add(appointment);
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
      final index = _localAppointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _localAppointments[index] = appointment;
      }
    } catch (e) {
      final index = _localAppointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _localAppointments[index] = appointment;
      }
    }
  }

  @override
  Future<void> deleteAppointment(String id) async {
    try {
      await _firestore.collection('appointments').doc(id).delete();
      _localAppointments.removeWhere((a) => a.id == id);
    } catch (e) {
      _localAppointments.removeWhere((a) => a.id == id);
    }
  }
}
