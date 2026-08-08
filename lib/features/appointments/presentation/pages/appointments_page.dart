import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../../../../core/di/dependency_injection.dart';
import '../bloc/appointment_bloc.dart';
import '../bloc/appointment_event.dart';
import '../bloc/appointment_state.dart';
import '../../domain/entities/appointment.dart';
import 'package:intl/intl.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({Key? key}) : super(key: key);

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AppointmentBloc>()..add(LoadAppointments()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المواعيد • Appointments'),
          actions: [
            Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.only(right: 8.0, left: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.indigo, size: 28),
                  onPressed: () => _showAddAppointmentDialog(context),
                ),
              ),
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filters row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Scheduled', 'Completed', 'Cancelled'].map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          filter == 'All'
                              ? 'الكل (All)'
                              : filter == 'Scheduled'
                                  ? 'مجدول (Scheduled)'
                                  : filter == 'Completed'
                                      ? 'مكتمل (Completed)'
                                      : 'ملغي (Cancelled)',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.indigo,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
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
                      final filtered = state.appointments.where((app) {
                        if (_selectedFilter == 'All') return true;
                        return app.status.toLowerCase() == _selectedFilter.toLowerCase();
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text(
                                'لا توجد مواعيد حالياً',
                                style: TextStyle(color: Colors.grey[600], fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final appointment = filtered[idx];
                          final formattedDate = DateFormat('yyyy-MM-dd • hh:mm a').format(appointment.date);
                          final statusColor = appointment.status.toLowerCase() == 'scheduled'
                              ? Colors.blue
                              : appointment.status.toLowerCase() == 'completed'
                                  ? const Color(0xFF10B981)
                                  : Colors.red;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: PremiumCard(
                              onTap: () => _showAppointmentDetails(context, appointment),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: statusColor.withOpacity(0.1),
                                    child: Icon(Icons.person, color: statusColor),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          appointment.patientName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'الطبيب: ${appointment.doctorName}',
                                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formattedDate,
                                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      appointment.status,
                                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  )
                                ],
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

  void _showAppointmentDetails(BuildContext context, Appointment app) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تفاصيل الموعد',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  )
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              _buildDetailRow(context, Icons.person_outline, 'المريض / Patient', app.patientName),
              _buildDetailRow(context, Icons.medical_services_outlined, 'الطبيب / Doctor', app.doctorName),
              _buildDetailRow(context, Icons.calendar_month_outlined, 'التاريخ / Date', DateFormat('yyyy-MM-dd • hh:mm a').format(app.date)),
              _buildDetailRow(context, Icons.info_outline, 'الحالة / Status', app.status),
              _buildDetailRow(context, Icons.notes_outlined, 'ملاحظات / Notes', app.notes ?? 'لا توجد ملاحظات'),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddAppointmentDialog(BuildContext parentContext) {
    final nameController = TextEditingController();
    final doctorController = TextEditingController();
    final notesController = TextEditingController();
    DateTime selectedDateTime = DateTime.now().add(const Duration(days: 1));
    String selectedStatus = 'Scheduled';

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('حجز موعد جديد • New Appointment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم المريض / Patient Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: doctorController,
                  decoration: const InputDecoration(labelText: 'اسم الطبيب / Doctor Name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  items: ['Scheduled', 'Completed', 'Cancelled'].map((s) {
                    return DropdownMenuItem(value: s, child: Text(s));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) selectedStatus = val;
                  },
                  decoration: const InputDecoration(labelText: 'الحالة / Status'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(labelText: 'ملاحظات / Notes'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDateTime,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (pickedDate != null) {
                      final pickedTime = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                      );
                      if (pickedTime != null) {
                        selectedDateTime = DateTime(
                          pickedDate.year,
                          pickedDate.month,
                          pickedDate.day,
                          pickedTime.hour,
                          pickedTime.minute,
                        );
                      }
                    }
                  },
                  child: const Text('اختر التاريخ والوقت / Choose Date & Time'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء / Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty && doctorController.text.trim().isNotEmpty) {
                  final newApp = Appointment(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    patientId: 'p_${DateTime.now().millisecondsSinceEpoch}',
                    patientName: nameController.text.trim(),
                    doctorId: 'doc_1',
                    doctorName: doctorController.text.trim(),
                    date: selectedDateTime,
                    status: selectedStatus,
                    notes: notesController.text.trim(),
                  );
                  parentContext.read<AppointmentBloc>().add(AddAppointment(newApp));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('حفظ / Save'),
            )
          ],
        );
      },
    );
  }
}
