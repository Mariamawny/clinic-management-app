import 'package:flutter_bloc/flutter_bloc.dart';
import 'patient_event.dart';
import 'patient_state.dart';
import '../../domain/repositories/patient_repository.dart';

class PatientBloc extends Bloc<PatientEvent, PatientState> {
  final PatientRepository repository;

  PatientBloc({required this.repository}) : super(PatientInitial()) {
    on<LoadPatientsEvent>(_onLoadPatients);
    on<AddPatientEvent>(_onAddPatient);
    on<UpdatePatientEvent>(_onUpdatePatient);
    on<DeletePatientEvent>(_onDeletePatient);
  }

  Future<void> _onLoadPatients(LoadPatientsEvent event, Emitter<PatientState> emit) async {
    emit(PatientLoading());
    try {
      final patients = await repository.getPatients();
      emit(PatientLoaded(patients));
    } catch (e) {
      emit(PatientError(e.toString()));
    }
  }

  Future<void> _onAddPatient(AddPatientEvent event, Emitter<PatientState> emit) async {
    try {
      await repository.addPatient(event.patient);
      // Reload patients list to reflect changes
      final patients = await repository.getPatients();
      emit(PatientLoaded(patients));
    } catch (e) {
      emit(PatientError(e.toString()));
    }
  }

  Future<void> _onUpdatePatient(UpdatePatientEvent event, Emitter<PatientState> emit) async {
    try {
      await repository.updatePatient(event.patient);
      final patients = await repository.getPatients();
      emit(PatientLoaded(patients));
    } catch (e) {
      emit(PatientError(e.toString()));
    }
  }

  Future<void> _onDeletePatient(DeletePatientEvent event, Emitter<PatientState> emit) async {
    try {
      await repository.deletePatient(event.id);
      final patients = await repository.getPatients();
      emit(PatientLoaded(patients));
    } catch (e) {
      emit(PatientError(e.toString()));
    }
  }
}
