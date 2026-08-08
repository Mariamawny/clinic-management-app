import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../bloc/appointment_bloc.dart';
import '../bloc/appointment_event.dart';
import '../bloc/appointment_state.dart';
import 'package:intl/intl.dart';
class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Navigate to Create Appointment
            },
          )
        ],
      ),
      body: BlocProvider(
        create: (context) => context.read<AppointmentBloc>()..add(LoadAppointments()),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upcoming Appointments',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<AppointmentBloc, AppointmentState>(
                  builder: (context, state) {
                    if (state is AppointmentLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is AppointmentError) {
                      return Center(child: Text('Error: ${state.message}'));
                    } else if (state is AppointmentLoaded) {
                      if (state.appointments.isEmpty) {
                        return const Center(child: Text('No upcoming appointments.'));
                      }
                      return ListView.builder(
                        itemCount: state.appointments.length,
                        itemBuilder: (context, index) {
                          final appointment = state.appointments[index];
                          final formattedDate = DateFormat('MMM d, yyyy • h:mm a').format(appointment.date);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: PremiumCard(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.person_outline),
                                ),
                                title: Text(appointment.patientName),
                                subtitle: Text('$formattedDate • ${appointment.doctorName}'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  // TODO: Open Appointment Details
                                },
                              ),
                            ),
                          );
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
