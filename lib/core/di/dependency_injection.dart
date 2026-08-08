import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../firebase_options.dart';

// Services
import '../services/ai_service.dart';

// Appointments Feature
import '../../features/appointments/domain/repositories/appointment_repository.dart';
import '../../features/appointments/data/repositories/appointment_repository_impl.dart';
import '../../features/appointments/presentation/bloc/appointment_bloc.dart';

// Patients Feature
import '../../features/patients/domain/repositories/patient_repository.dart';
import '../../features/patients/data/repositories/patient_repository_impl.dart';
import '../../features/patients/presentation/bloc/patient_bloc.dart';

// Billing Feature
import '../../features/billing/domain/repositories/invoice_repository.dart';
import '../../features/billing/data/repositories/invoice_repository_impl.dart';
import '../../features/billing/presentation/bloc/invoice_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDI() async {
  // Initialize Firebase (if not already initialized in main)
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Firebase Instances
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  
  // Services
  sl.registerLazySingleton<AIService>(() => AIService());
  
  // Repositories
  sl.registerLazySingleton<AppointmentRepository>(() => AppointmentRepositoryImpl(sl<FirebaseFirestore>()));
  sl.registerLazySingleton<PatientRepository>(() => PatientRepositoryImpl(sl<FirebaseFirestore>()));
  sl.registerLazySingleton<InvoiceRepository>(() => InvoiceRepositoryImpl(sl<FirebaseFirestore>()));
  
  // Blocs/Cubits
  sl.registerFactory<AppointmentBloc>(() => AppointmentBloc(repository: sl<AppointmentRepository>()));
  sl.registerFactory<PatientBloc>(() => PatientBloc(repository: sl<PatientRepository>()));
  sl.registerFactory<InvoiceBloc>(() => InvoiceBloc(repository: sl<InvoiceRepository>()));
}
