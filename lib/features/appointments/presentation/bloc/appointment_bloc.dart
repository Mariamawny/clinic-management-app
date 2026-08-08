import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/appointment_repository.dart';
import 'appointment_event.dart';
import 'appointment_state.dart';

class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final AppointmentRepository repository;

  AppointmentBloc({required this.repository}) : super(AppointmentInitial()) {
    on<LoadAppointments>((event, emit) async {
      emit(AppointmentLoading());
      try {
        final appointments = await repository.getAppointments();
        emit(AppointmentLoaded(appointments));
      } catch (e) {
        emit(AppointmentError(e.toString()));
      }
    });

    on<AddAppointment>((event, emit) async {
      try {
        await repository.addAppointment(event.appointment);
        final appointments = await repository.getAppointments();
        emit(AppointmentLoaded(appointments));
      } catch (e) {
        emit(AppointmentError(e.toString()));
      }
    });

    on<UpdateAppointment>((event, emit) async {
      try {
        await repository.updateAppointment(event.appointment);
        final appointments = await repository.getAppointments();
        emit(AppointmentLoaded(appointments));
      } catch (e) {
        emit(AppointmentError(e.toString()));
      }
    });

    on<DeleteAppointment>((event, emit) async {
      try {
        await repository.deleteAppointment(event.id);
        final appointments = await repository.getAppointments();
        emit(AppointmentLoaded(appointments));
      } catch (e) {
        emit(AppointmentError(e.toString()));
      }
    });
  }
}
