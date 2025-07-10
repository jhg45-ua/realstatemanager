enum IncidentState { todo, inProgress, done }

class Incident {
  final String incidentId;
  final String description;
  final IncidentState state;
  final DateTime reportDate;
  final DateTime? resolveDate;
  final String apartmentId; // Relación con apartamentos
  final String companyId; // Relación con empresas de mantenimiento
  final String operatorId; // Relación con operadores

  Incident({
    required this.incidentId,
    required this.description,
    required this.state,
    required this.reportDate,
    this.resolveDate,
    required this.apartmentId,
    required this.companyId,
    required this.operatorId,
  });

  // Constructor factory para crear un Incident desde JSON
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
    );
  }
  
  // Helper method to extract ID from potentially expanded relations
  static String _extractId(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['\$id'] as String? ?? '';
    }
    return value as String? ?? '';
  }
  
  // Helper method to parse dates safely
  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    if (dateValue is DateTime) return dateValue;
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }
  
  // Helper method to convert string to IncidentState safely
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

  // Método para convertir un Incident a JSON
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
        other.operatorId == operatorId;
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
        operatorId.hashCode;
  }

  @override
  String toString() {
    return 'Incident(incidentId: $incidentId, description: $description, state: $state, reportDate: $reportDate, resolveDate: $resolveDate, apartmentId: $apartmentId, companyId: $companyId, operatorId: $operatorId)';
  }
}
