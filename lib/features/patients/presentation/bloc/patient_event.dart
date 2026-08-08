import 'package:equatable/equatable.dart';
import '../../data/models/patient_model.dart';

abstract class PatientEvent extends Equatable {
  const PatientEvent();

  @override
  List<Object> get props => [];
}

class LoadPatientsEvent extends PatientEvent {}

class AddPatientEvent extends PatientEvent {
  final PatientModel patient;

  const AddPatientEvent(this.patient);

  @override
  List<Object> get props => [patient];
}
