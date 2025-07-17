// Central export file for all use cases in the application
// Provides a single point of import for business logic operations

// Use cases are organized by feature:
// - auth: Authentication related operations (login, signup, logout, etc.)
// - db: Database operations for users (CRUD operations)
// - incidents: Incident management operations
// - apartments: Apartment management operations

// Authentication use cases
export 'package:realstatemanager/domain/usecases/auth/login_user.dart';
export 'package:realstatemanager/domain/usecases/auth/signup_user.dart';
export 'package:realstatemanager/domain/usecases/auth/logout_user.dart';
export 'package:realstatemanager/domain/usecases/auth/login_with_google.dart';
export 'package:realstatemanager/domain/usecases/auth/create_email_verification.dart';
export 'package:realstatemanager/domain/usecases/auth/update_email_verification.dart';
export 'package:realstatemanager/domain/usecases/auth/update_user_labels.dart';
export 'package:realstatemanager/domain/usecases/auth/get_current_user.dart';
export 'package:realstatemanager/domain/usecases/auth/is_new_user.dart';

// Database operations for users
export 'package:realstatemanager/domain/usecases/db/add_user.dart';
export 'package:realstatemanager/domain/usecases/db/get_user_by_id.dart';
export 'package:realstatemanager/domain/usecases/db/get_owner_by_id.dart';
export 'package:realstatemanager/domain/usecases/db/get_company_by_id.dart';
export 'package:realstatemanager/domain/usecases/db/get_operator_by_id.dart';
export 'package:realstatemanager/domain/usecases/db/update_user.dart';
export 'package:realstatemanager/domain/usecases/db/update_owner.dart';
export 'package:realstatemanager/domain/usecases/db/update_company.dart';
export 'package:realstatemanager/domain/usecases/db/update_operator.dart';
export 'package:realstatemanager/domain/usecases/db/create_missing_user_document_usecase.dart';

// Incident management use cases
export 'package:realstatemanager/domain/usecases/incidents/incidents_usecases.dart';

// Storage use cases
export 'package:realstatemanager/domain/usecases/storage/storage_usecases.dart';

// Apartment management use cases
export 'package:realstatemanager/domain/usecases/apartments/create_apartment_usecase.dart';
export 'package:realstatemanager/domain/usecases/apartments/get_all_apartments_usecase.dart';
export 'package:realstatemanager/domain/usecases/apartments/get_apartments_by_owner_usecase.dart';
export 'package:realstatemanager/domain/usecases/apartments/get_apartment_by_id_usecase.dart';