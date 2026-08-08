import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../bloc/patient_bloc.dart';
import '../bloc/patient_event.dart';
import '../bloc/patient_state.dart';
import '../../data/models/patient_model.dart';
import '../../../../shared/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PatientBloc>()..add(LoadPatientsEvent()),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('سجل المرضى • Patient Registry'),
          actions: [
            Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: IconButton(
                  icon: const Icon(Icons.person_add_alt_1, color: Colors.indigo, size: 28),
                  onPressed: () => _showAddPatientDialog(context),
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
              // Search field
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  labelText: 'بحث عن مريض / Search Patient',
                  prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = "";
                            });
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<PatientBloc, PatientState>(
                  builder: (context, state) {
                    if (state is PatientLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is PatientLoaded) {
                      final filtered = state.patients.where((p) {
                        return p.name.toLowerCase().contains(_searchQuery) ||
                            p.phone.contains(_searchQuery) ||
                            (p.email?.toLowerCase().contains(_searchQuery) ?? false);
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search_outlined, size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery.isEmpty ? 'لا يوجد مرضى مسجلين' : 'لم يتم العثور على نتائج',
                                style: TextStyle(color: Colors.grey[600], fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final patient = filtered[index];
                          final dobFormatted = DateFormat('yyyy-MM-dd').format(patient.dateOfBirth);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: PremiumCard(
                              onTap: () => _showPatientDetailsDrawer(context, patient),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                    child: Text(
                                      patient.name.isNotEmpty ? patient.name.substring(0, 1) : '?',
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          patient.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'الجوال: ${patient.phone}',
                                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'تاريخ الميلاد: $dobFormatted • الجنس: ${patient.gender}',
                                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, color: Colors.grey)
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else if (state is PatientError) {
                      return Center(child: Text('Error: ${state.message}'));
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

  void _showPatientDetailsDrawer(BuildContext context, PatientModel patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (_, controller) {
            return SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ملف المريض الكامل / Patient Profile',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      )
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildProfileRow(Icons.person, 'الاسم الكامل', patient.name),
                  _buildProfileRow(Icons.phone, 'رقم الجوال', patient.phone),
                  _buildProfileRow(Icons.email, 'البريد الإلكتروني', patient.email ?? 'غير متوفر'),
                  _buildProfileRow(Icons.cake, 'تاريخ الميلاد', DateFormat('yyyy-MM-dd').format(patient.dateOfBirth)),
                  _buildProfileRow(Icons.wc, 'الجنس', patient.gender),
                  const SizedBox(height: 16),
                  const Text(
                    '📋 التاريخ المرضي / Medical History:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  if (patient.medicalHistory.isEmpty)
                    const Text('لا يوجد تاريخ مرضي مسجل.', style: TextStyle(color: Colors.grey))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: patient.medicalHistory.map((item) {
                        return Chip(
                          label: Text(item),
                          backgroundColor: Colors.red.withOpacity(0.05),
                          side: BorderSide(color: Colors.red.withOpacity(0.2)),
                          labelStyle: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo, size: 22),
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

  void _showAddPatientDialog(BuildContext parentContext) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final historyController = TextEditingController();
    String selectedGender = 'ذكر';
    DateTime selectedDob = DateTime(1990, 1, 1);

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('إضافة مريض جديد • New Patient'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل / Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الجوال / Phone'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني / Email'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  items: ['ذكر', 'أنثى'].map((g) {
                    return DropdownMenuItem(value: g, child: Text(g));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) selectedGender = val;
                  },
                  decoration: const InputDecoration(labelText: 'الجنس / Gender'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: historyController,
                  decoration: const InputDecoration(labelText: 'تاريخ مرضي (افصل بفواصل) / Medical History'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDob,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      selectedDob = pickedDate;
                    }
                  },
                  child: const Text('اختر تاريخ الميلاد / Choose Birthdate'),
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
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                final email = emailController.text.trim();
                final historyText = historyController.text.trim();

                if (name.isNotEmpty && phone.isNotEmpty) {
                  final listHistory = historyText.isNotEmpty
                      ? historyText.split(',').map((s) => s.trim()).toList()
                      : <String>[];

                  final newPatient = PatientModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    phone: phone,
                    email: email.isNotEmpty ? email : null,
                    dateOfBirth: selectedDob,
                    gender: selectedGender,
                    medicalHistory: listHistory,
                    lastVisit: DateTime.now(),
                  );

                  parentContext.read<PatientBloc>().add(AddPatientEvent(newPatient));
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
