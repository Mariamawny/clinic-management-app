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

class UpdatePatientEvent extends PatientEvent {
  final PatientModel patient;

  const UpdatePatientEvent(this.patient);

  @override
  List<Object> get props => [patient];
}

class DeletePatientEvent extends PatientEvent {
  final String id;

  const DeletePatientEvent(this.id);

  @override
  List<Object> get props => [id];
}
