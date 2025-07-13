// Central export file for all domain models in the application
// Provides a single point of import for all entity classes
 
// Domain models represent the core business entities:
// - User: Base user entity with authentication information
// - Owner: Property owner with contact and property details
// - Operator: Maintenance operator with specialization info
// - MaintenanceCompany: Company providing maintenance services
// - Apartment: Rental property with location and type information
// - Incident: Maintenance/repair requests linking apartments, companies, and operators

export 'package:realstatemanager/domain/models/user.dart';
export 'package:realstatemanager/domain/models/owner.dart';
export 'package:realstatemanager/domain/models/operator.dart';
export 'package:realstatemanager/domain/models/maintenance_company.dart';
export 'package:realstatemanager/domain/models/apartment.dart';
export 'package:realstatemanager/domain/models/incident.dart';