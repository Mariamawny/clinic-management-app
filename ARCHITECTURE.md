# Architecture Explanation & Firebase Setup Guide

## Architecture Overview (Clean Architecture + DDD)

We are using a Domain-Driven Design approach combined with Clean Architecture principles. This ensures that the application is scalable, testable, and maintainable.

### Layers

1. **Presentation Layer (`presentation/`)**:
   - Contains UI elements (Pages, Widgets).
   - Contains State Management (Bloc / Cubit).
   - Listens to state changes and updates the UI.
   - Example: `dashboard_page.dart`, `appointments_cubit.dart`.

2. **Domain Layer (`domain/`)**:
   - Contains core business logic.
   - Contains Entities and Repositories (Interfaces).
   - Independent of any external libraries or frameworks (except core Dart).
   - Example: `appointment.dart` (Entity), `appointment_repository.dart` (Abstract class).

3. **Data Layer (`data/`)**:
   - Implements the repositories defined in the Domain layer.
   - Contains Models (extensions of Entities with serialization logic like `fromJson`/`toJson`).
   - Contains Data Sources (Remote for Firebase, Local for Hive).
   - Example: `appointment_model.dart`, `firebase_appointment_datasource.dart`.

4. **Core Layer (`core/`)**:
   - Contains configuration, routing (`app_router.dart`), dependency injection (`dependency_injection.dart`), theme (`app_theme.dart`), and constants.

## Firebase Setup Guide

To connect this Flutter application to Firebase, follow these steps:

1. **Install Firebase CLI**:
   Ensure you have the Firebase CLI installed on your machine.
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase**:
   ```bash
   firebase login
   ```

3. **Install FlutterFire CLI**:
   ```bash
   dart pub global activate flutterfire_cli
   ```

4. **Configure Firebase for the Project**:
   Run the following command at the root of the project to configure Firebase for all platforms (Android, iOS, Web):
   ```bash
   flutterfire configure --project clinicos-ai-project-id
   ```
   *Note: Replace `clinicos-ai-project-id` with your actual Firebase project ID.*

5. **Initialize Firebase in `main.dart`**:
   The `dependency_injection.dart` already has the initialization code commented out. Uncomment it once the `firebase_options.dart` file is generated.
   ```dart
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```

## Cloud Functions Setup (WhatsApp Reminders)

The automated patient reminder workflow is implemented using Firebase Cloud Functions.

1. Navigate to the `firebase/functions` directory.
2. Run `npm install` to install dependencies (firebase-admin, firebase-functions, axios).
3. Set your WhatsApp Business API credentials in Firebase environment configurations:
   ```bash
   firebase functions:config:set whatsapp.token="YOUR_TOKEN" whatsapp.phone_id="YOUR_PHONE_ID"
   ```
4. Deploy the functions:
   ```bash
   firebase deploy --only functions
   ```
