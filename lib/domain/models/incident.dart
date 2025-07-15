/// Enumeration of possible incident states in the system
enum IncidentState { todo, inProgress, done }

/// Incident domain model representing a maintenance or repair request
/// Links apartments with maintenance companies and operators
class Incident {
  final String incidentId;
  final String description;     // Description of the incident/problem
  final IncidentState state;    // Current status of the incident
  final DateTime reportDate;    // When the incident was reported
  final DateTime? resolveDate;  // When the incident was resolved (nullable)
  final String apartmentId;     // Reference to the affected apartment
  final String companyId;       // Reference to the assigned maintenance company
  final String operatorId;      // Reference to the assigned operator
  final List<String> imageID;   // List of image IDs in Appwrite Storage

  Incident({
    required this.incidentId,
    required this.description,
    required this.state,
    required this.reportDate,
    this.resolveDate,
    required this.apartmentId,
    required this.companyId,
    required this.operatorId,
    this.imageID = const [],
  });

  /// Factory constructor to create an Incident from JSON data
  /// Handles various data formats and provides safe defaults
  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      incidentId: json['incidentId'] as String? ?? '',
      description: json['description'] as String? ?? '',
      state: json['state'] is IncidentState 
          ? json['state'] as IncidentState
          : _stateFromString(json['state'] as String? ?? 'todo'),
      reportDate: _parseDate(json['reportDate']),
      resolveDate: json['resolveDate'] != null ? _parseDate(json['resolveDate']) : null,
      apartmentId: _extractId(json['apartmentId']),
      companyId: _extractId(json['companyId']),
      operatorId: _extractId(json['operatorId']),
      imageID: _parseImageIds(json['imageID']),
    );
  }
  
  /// Helper method to parse image IDs from various formats
  static List<String> _parseImageIds(dynamic imageIds) {
    if (imageIds == null) return [];
    if (imageIds is List) {
      return imageIds.map((id) => id.toString()).toList();
    }
    if (imageIds is String && imageIds.isNotEmpty) {
      return [imageIds];
    }
    return [];
  }
  
  /// Helper method to extract ID from potentially expanded relations
  /// Handles both string IDs and object references with $id field
  static String _extractId(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['\$id'] as String? ?? '';
    }
    return value as String? ?? '';
  }
  
  /// Helper method to safely parse date values from various formats
  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    if (dateValue is DateTime) return dateValue;
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }
  
  /// Helper method to safely convert string to IncidentState enum
  static IncidentState _stateFromString(String value) {
    switch (value.toLowerCase()) {
      case 'todo':
        return IncidentState.todo;
      case 'inprogress':
      case 'in_progress':
        return IncidentState.inProgress;
      case 'done':
        return IncidentState.done;
      default:
        return IncidentState.todo;
    }
  }

  /// Converts the Incident instance to a JSON Map
  Map<String, dynamic> toJson() {
    return {
      'incidentId': incidentId,
      'description': description,
      'state': state.toString().split('.').last,
      'reportDate': reportDate.toIso8601String(),
      'resolveDate': resolveDate?.toIso8601String(),
      'apartmentId': apartmentId,
      'companyId': companyId,
      'operatorId': operatorId,
      'imageID': imageID,
    };
  }

  // Método copyWith para crear una nueva instancia con valores actualizados
  Incident copyWith({
    String? incidentId,
    String? description,
    IncidentState? state,
    DateTime? reportDate,
    DateTime? resolveDate,
    String? apartmentId,
    String? companyId,
    String? operatorId,
    List<String>? imageID,
  }) {
    return Incident(
      incidentId: incidentId ?? this.incidentId,
      description: description ?? this.description,
      state: state ?? this.state,
      reportDate: reportDate ?? this.reportDate,
      resolveDate: resolveDate ?? this.resolveDate,
      apartmentId: apartmentId ?? this.apartmentId,
      companyId: companyId ?? this.companyId,
      operatorId: operatorId ?? this.operatorId,
      imageID: imageID ?? this.imageID,
    );
  }

  // Método auxiliar para verificar si el incidente está resuelto
  bool get isResolved => state == IncidentState.done;

  // Método auxiliar para verificar si el incidente está activo
  bool get isActive => state == IncidentState.todo || state == IncidentState.inProgress;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Incident &&
        other.incidentId == incidentId &&
        other.description == description &&
        other.state == state &&
        other.reportDate == reportDate &&
        other.resolveDate == resolveDate &&
        other.apartmentId == apartmentId &&
        other.companyId == companyId &&
        other.operatorId == operatorId &&
        _listEquals(other.imageID, imageID);
  }
  
  /// Helper method to compare lists
  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    return incidentId.hashCode ^
        description.hashCode ^
        state.hashCode ^
        reportDate.hashCode ^
        resolveDate.hashCode ^
        apartmentId.hashCode ^
        companyId.hashCode ^
        operatorId.hashCode ^
        imageID.fold(0, (prev, id) => prev ^ id.hashCode);
  }

  @override
  String toString() {
    return 'Incident(incidentId: $incidentId, description: $description, state: $state, reportDate: $reportDate, resolveDate: $resolveDate, apartmentId: $apartmentId, companyId: $companyId, operatorId: $operatorId, imageID: $imageID)';
  }
}
