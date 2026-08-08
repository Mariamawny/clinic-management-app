import 'package:flutter_bloc/flutter_bloc.dart';
import 'patient_event.dart';
import 'patient_state.dart';
import '../../data/models/patient_model.dart';

class PatientBloc extends Bloc<PatientEvent, PatientState> {
  PatientBloc() : super(PatientInitial()) {
    on<LoadPatientsEvent>(_onLoadPatients);
    on<AddPatientEvent>(_onAddPatient);
  }

  void _onLoadPatients(LoadPatientsEvent event, Emitter<PatientState> emit) async {
    emit(PatientLoading());
    try {
      // TODO: Fetch from Firebase
      await Future.delayed(const Duration(seconds: 1)); // Simulate network request
      
      final mockPatients = [
        PatientModel(
          id: '1',
          name: 'أحمد محمود',
          phone: '+966500000001',
          dateOfBirth: DateTime(1990, 5, 12),
          gender: 'ذكر',
          medicalHistory: ['حساسية بنسلين'],
          lastVisit: DateTime.now().subtract(const Duration(days: 5)),
        ),
        PatientModel(
          id: '2',
          name: 'سارة خالد',
          phone: '+966500000002',
          dateOfBirth: DateTime(1985, 10, 22),
          gender: 'أنثى',
          medicalHistory: [],
          lastVisit: DateTime.now().subtract(const Duration(days: 12)),
        ),
      ];
      
      emit(PatientLoaded(mockPatients));
    } catch (e) {
      emit(PatientError(e.toString()));
    }
  }

  void _onAddPatient(AddPatientEvent event, Emitter<PatientState> emit) async {
    // TODO: Add to Firebase
  }
}
