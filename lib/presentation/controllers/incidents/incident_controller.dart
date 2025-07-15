import 'logging_config_incident_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/domain/usecases/usecases.dart';
import 'package:realstatemanager/presentation/providers/providers.dart';

// Estados posibles del proceso de reportar incidencia
enum IncidentReportState { initial, loading, success, error }

// Provider para los casos de uso de incidencias
final createIncidentUseCaseProvider = Provider<CreateIncidentUseCase>((ref) {
  final dbRepository = ref.watch(dbRepositoryProvider);
  return CreateIncidentUseCase(dbRepository);
});

final getIncidentsUseCaseProvider = Provider<GetIncidentsUseCase>((ref) {
  final dbRepository = ref.watch(dbRepositoryProvider);
  return GetIncidentsUseCase(dbRepository);
});

final updateIncidentUseCaseProvider = Provider<UpdateIncidentUseCase>((ref) {
  final dbRepository = ref.watch(dbRepositoryProvider);
  return UpdateIncidentUseCase(dbRepository);
});

// Provider para el controlador de incidencias
final incidentControllerProvider = StateNotifierProvider<IncidentController, IncidentControllerState>((ref) {
  return IncidentController(ref);
});

// Clase para el estado del controlador de incidencias
class IncidentControllerState {
  final IncidentReportState reportState;
  final List<Incident> incidents;
  final String? errorMessage;
  final bool isLoadingIncidents;

  IncidentControllerState({
    this.reportState = IncidentReportState.initial,
    this.incidents = const [],
    this.errorMessage,
    this.isLoadingIncidents = false,
  });

  IncidentControllerState copyWith({
    IncidentReportState? reportState,
    List<Incident>? incidents,
    String? errorMessage,
    bool? isLoadingIncidents,
    bool clearError = false,
  }) {
    return IncidentControllerState(
      reportState: reportState ?? this.reportState,
      incidents: incidents ?? this.incidents,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isLoadingIncidents: isLoadingIncidents ?? this.isLoadingIncidents,
    );
  }
}

// Clase para el controlador de incidencias
class IncidentController extends StateNotifier<IncidentControllerState> {
  final Ref _ref;

  IncidentController(this._ref) : super(IncidentControllerState());

  // Reportar una nueva incidencia
  Future<bool> reportIncident({
    required String description,
    required String apartmentId,
    required String companyId,
    required String operatorId,
    List<String> photoPaths = const [],
  }) async {
    if (description.trim().isEmpty) {
      incidentLogger.warning('Attempt to report incident with empty description.');
      state = state.copyWith(
        reportState: IncidentReportState.error,
        errorMessage: 'La descripción es requerida',
      );
      return false;
    }

    incidentLogger.info('Reporting incident: $description, apt: $apartmentId, company: $companyId, operator: $operatorId, photos: ${photoPaths.length}');
    state = state.copyWith(
      reportState: IncidentReportState.loading,
      clearError: true,
    );

    try {
      List<String> imageIDs = [];
      
      // Subir fotos si existen
      if (photoPaths.isNotEmpty) {
        incidentLogger.info('Uploading ${photoPaths.length} photos for incident...');
        final uploadUseCase = _ref.read(uploadIncidentPhotoUseCaseProvider);
        
        imageIDs = await uploadUseCase.uploadMultiple(filePaths: photoPaths);
        incidentLogger.info('Photos uploaded successfully. IDs: $imageIDs');
      }

      final createIncidentUseCase = _ref.read(createIncidentUseCaseProvider);
      await createIncidentUseCase(
        description: description,
        apartmentId: apartmentId,
        companyId: companyId,
        operatorId: operatorId,
        imageIDs: imageIDs,
      );

      incidentLogger.info('Incident successfully reported for apt: $apartmentId');
      state = state.copyWith(
        reportState: IncidentReportState.success,
      );

      // Recargar incidencias
      await loadIncidents();

      return true;
    } catch (e, stack) {
      incidentLogger.severe('Error reporting incident: $e', e, stack);
      state = state.copyWith(
        reportState: IncidentReportState.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Cargar todas las incidencias
  Future<void> loadIncidents() async {
    incidentLogger.info('Loading all incidents...');
    state = state.copyWith(isLoadingIncidents: true);

    try {
      final getIncidentsUseCase = _ref.read(getIncidentsUseCaseProvider);
      final incidents = await getIncidentsUseCase.getAllIncidents();

      incidentLogger.info('Incidents loaded: ${incidents.length}');
      state = state.copyWith(
        incidents: incidents,
        isLoadingIncidents: false,
      );
    } catch (e, stack) {
      incidentLogger.severe('Error loading incidents: $e', e, stack);
      state = state.copyWith(
        isLoadingIncidents: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Cargar incidencias por apartamento
  Future<void> loadIncidentsByApartment(String apartmentId) async {
    incidentLogger.info('Loading incidents by apartment: $apartmentId');
    state = state.copyWith(isLoadingIncidents: true);

    try {
      final getIncidentsUseCase = _ref.read(getIncidentsUseCaseProvider);
      final incidents = await getIncidentsUseCase.getIncidentsByApartment(apartmentId);

      incidentLogger.info('Incidents found for apt $apartmentId: ${incidents.length}');
      state = state.copyWith(
        incidents: incidents,
        isLoadingIncidents: false,
      );
    } catch (e, stack) {
      incidentLogger.severe('Error loading incidents by apartment: $e', e, stack);
      state = state.copyWith(
        isLoadingIncidents: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Cargar incidencias por empresa
  Future<void> loadIncidentsByCompany(String companyId) async {
    incidentLogger.info('Loading incidents by company: $companyId');
    state = state.copyWith(isLoadingIncidents: true);

    try {
      final getIncidentsUseCase = _ref.read(getIncidentsUseCaseProvider);
      final incidents = await getIncidentsUseCase.getIncidentsByCompany(companyId);

      incidentLogger.info('Incidents found for company $companyId: ${incidents.length}');
      state = state.copyWith(
        incidents: incidents,
        isLoadingIncidents: false,
      );
    } catch (e, stack) {
      incidentLogger.severe('Error loading incidents by company: $e', e, stack);
      state = state.copyWith(
        isLoadingIncidents: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Cargar incidencias por operador
  Future<void> loadIncidentsByOperator(String operatorId) async {
    incidentLogger.info('Cargando incidencias por operador: $operatorId');
    state = state.copyWith(isLoadingIncidents: true);

    try {
      final getIncidentsUseCase = _ref.read(getIncidentsUseCaseProvider);
      final incidents = await getIncidentsUseCase.getIncidentsByOperator(operatorId);

      incidentLogger.info('Incidencias encontradas para operador $operatorId: ${incidents.length}');
      state = state.copyWith(
        incidents: incidents,
        isLoadingIncidents: false,
      );
    } catch (e, stack) {
      incidentLogger.severe('Error al cargar incidencias por operador: $e', e, stack);
      state = state.copyWith(
        isLoadingIncidents: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Cargar incidencias por propietario
  Future<void> loadIncidentsByOwner(String ownerId) async {
    incidentLogger.info('Cargando incidencias por propietario: $ownerId');
    state = state.copyWith(isLoadingIncidents: true);

    try {
      final getIncidentsUseCase = _ref.read(getIncidentsUseCaseProvider);
      final incidents = await getIncidentsUseCase.getIncidentsByOwner(ownerId);

      incidentLogger.info('Incidencias encontradas para propietario $ownerId: ${incidents.length}');
      state = state.copyWith(
        incidents: incidents,
        isLoadingIncidents: false,
      );
    } catch (e, stack) {
      incidentLogger.severe('Error al cargar incidencias por propietario: $e', e, stack);
      state = state.copyWith(
        isLoadingIncidents: false,
        errorMessage: e.toString(),
      );
    }
  }

  // Actualizar estado de una incidencia
  Future<bool> updateIncidentState(String incidentId, IncidentState newState) async {
    incidentLogger.info('Actualizando estado de incidencia $incidentId a $newState');
    try {
      final updateIncidentUseCase = _ref.read(updateIncidentUseCaseProvider);
      await updateIncidentUseCase.updateIncidentState(incidentId, newState);

      incidentLogger.info('Estado de incidencia $incidentId actualizado a $newState');
      // Recargar incidencias
      await loadIncidents();

      return true;
    } catch (e, stack) {
      incidentLogger.severe('Error al actualizar estado de incidencia $incidentId: $e', e, stack);
      state = state.copyWith(
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // Limpiar el estado del reporte
  void clearReportState() {
    state = state.copyWith(
      reportState: IncidentReportState.initial,
      clearError: true,
    );
  }

  // Limpiar error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  // Limpiar incidencias (útil para logout)
  void clearIncidents() {
    state = state.copyWith(
      incidents: [],
      reportState: IncidentReportState.initial,
      isLoadingIncidents: false,
      clearError: true,
    );
  }
}
