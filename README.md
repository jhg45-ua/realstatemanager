# Incident Management - Cross-Platform Application

This project is a cross-platform application developed with **Flutter** and **Appwrite**, designed to simplify communication between apartment owners and maintenance companies. Owners can report incidents (such as problems with blinds or showers) and companies can manage these incidents, providing responses and updating their status.

---

## Main Features
### For Owners:
- Registration and login.
- Create incidents with description, photos, and priority level.
- Check the status of their incidents.
- Receive real-time notifications.

### For Maintenance Companies:
- Registration and login.
- View incidents reported by owners.
- Respond to incidents and update their status.
- Real-time notifications when an incident is created or updated.

---

## Technologies Used
### Frontend:
- **Flutter**: Efficient cross-platform development with a native interface.
- **Dart**: Programming language optimized for mobile applications.

### Backend:
- **Appwrite**: Platform for managing authentication, database, file storage, and real-time notifications.

### Infrastructure:
- **Docker**: For deploying Appwrite locally or in the cloud.

---

## Project Setup
### 1. Prerequisites
- Flutter installed on your system. You can follow the installation guide at [flutter.dev](https://flutter.dev/docs/get-started/install).
- Docker installed (if you plan to use Appwrite locally).

### 2. Installation
1. Clone this repository:
   ```bash
   git clone https://github.com/usuario/RealStateManager.git
   cd RealStateManager
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Set up the project in Appwrite:
   - Create a new project in the Appwrite dashboard.
   - Set up collections for users, companies, and incidents.
   - Obtain the `project_id` and your Appwrite server endpoint.

4. Set up environment variables:
   - Create a `.env` file at the root of the project and add:
     ```env
     APPWRITE_ENDPOINT=http://localhost/v1
     APPWRITE_PROJECT_ID=your_project_id
     ```

5. Start the project:
   ```bash
   flutter run
   ```

---

## Project Structure
```plaintext
realstatemanager/
├── lib/                                # Main app source code
│   ├── confg/                          # Global app configuration
│   │   ├── appwrite_provider.dart      # Appwrite configuration
│   │   ├── logging_config.dart         # Logging configuration
│   │   ├── router/                     # Navigation and routes
│   │   │   └── app_router.dart         # Route configuration
│   │   ├── theme/                      # App theme
│   │   │   └── app_theme.dart          # Theme configuration
│   │   └── example_data/               # Example and mock data
│   │       ├── mock_data_db.dart       # Mock database data
│   │       ├── mock_db.dart            # Mock database
│   │       └── mock_model_db.dart      # Mock models
│   │
│   ├── data/                           # Data layer
│   │   └── repositories/               # Repository implementations
│   │       ├── auth_repository_impl.dart
│   │       ├── db_repository_impl.dart
│   │       └── users_repository_impl.dart
│   │
│   ├── domain/                         # Domain layer
│   │   ├── models/                     # Domain models
│   │   │   ├── apartment.dart          # Apartment model
│   │   │   ├── incident.dart           # Incident model
│   │   │   ├── maintenance_company.dart # Maintenance company model
│   │   │   ├── model_relationships.dart # Model relationships
│   │   │   ├── models.dart             # Model exports
│   │   │   ├── operator.dart           # Operator model
│   │   │   ├── owner.dart              # Owner model
│   │   │   └── user.dart               # User model
│   │   ├── repositories/               # Repository contracts
│   │   │   ├── auth_repository.dart    # Auth repository
│   │   │   ├── db_repository.dart      # Database repository
│   │   │   └── users_repository.dart   # Users repository
│   │   └── usecases/                   # Use cases
│   │       ├── auth/                   # Auth use cases
│   │       ├── db/                     # Database use cases
│   │       └── usecases.dart           # Use case exports
│   │
│   ├── presentation/                   # Presentation layer
│   │   ├── controllers/                # UI logic controllers
│   │   │   ├── auth/                   # Auth controllers
│   │   │   ├── profile/                # Profile controllers
│   │   │   └── controllers.dart        # Controller exports
│   │   ├── providers/                  # State providers
│   │   │   ├── auth_provider.dart      # Auth provider
│   │   │   ├── db_provider.dart        # Database provider
│   │   │   ├── providers.dart          # Providers export
│   │   │   ├── theme_providers.dart    # Theme provider
│   │   │   └── users_provider.dart     # Users provider
│   │   ├── screens/                    # App screens
│   │   │   ├── auth/                   # Auth screens
│   │   │   ├── config/                 # Config screens
│   │   │   ├── home/                   # Home screen
│   │   │   ├── incidents/              # Incident screens
│   │   │   ├── profile/                # Profile screens
│   │   │   └── screens.dart            # Screens export
│   │   ├── widgets/                    # Reusable widgets
│   │   │   ├── custom_appbar.dart      # Custom AppBar
│   │   │   ├── custom_navigationbar.dart # Custom navigation bar
│   │   │   ├── custom_snackbar.dart    # Custom SnackBar
│   │   │   ├── loading_button.dart     # Loading button
│   │   │   ├── unfocus_on_tap.dart     # Unfocus on tap widget
│   │   │   ├── user_type_selection_dialog.dart # User type selection dialog
│   │   │   └── widgets.dart            # Widgets export
│   │   └── utils/                      # Presentation utilities
│   │
│   └── main.dart                       # App entry point
│
├── assets/                             # Resources like images and fonts
│   └── images/                         # App images
│       ├── logo-color-fixflats-light.png
│       └── PANTALLA-APP.png
├── android/                            # Android configuration
├── ios/                                # iOS configuration
├── web/                                # Web configuration
├── windows/                            # Windows configuration
├── linux/                              # Linux configuration
├── macos/                              # macOS configuration
├── test/                               # Unit and integration tests
├── pubspec.yaml                        # Project configuration and dependencies
└── README.md                           # Project documentation
```
## Appwrite Integration Example
### Registering an Incident
```dart
import 'package:appwrite/appwrite.dart';

final client = Client()
  ..setEndpoint('http://localhost/v1')
  ..setProject('your_project_id');

final databases = Databases(client);

await databases.createDocument(
  databaseId: 'DATABASE_ID',
  collectionId: 'COLLECTION_ID',
  documentId: 'unique()',
  data: {
    'descripcion': "Broken shower",
    'estado': "new",
    'propietario_id': "USER_ID",
    'empresa_id': "COMPANY_ID",
  },
);
```

### Real-Time Notifications
```dart
final realtime = Realtime(client);

realtime.subscribe(['collections.INCIDENCIAS.documents'], (response) {
  print('Notification: ${response.payload}');
});
```

---

## Next Steps
- Improve the user interface.
- Add support for multiple languages.
- Optimize the notification system.

---

## Contributions
Contributions are welcome! Please open an issue or pull request for any improvements or corrections.

---

## License
This project is licensed under the MIT License.