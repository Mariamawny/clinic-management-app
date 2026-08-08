import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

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
  
  // Core
  
  // External
  
  // Services
  
  // Repositories
  
  // Blocs/Cubits
}
