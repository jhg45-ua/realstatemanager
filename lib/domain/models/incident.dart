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
          : IncidentState.values.firstWhere(
              (e) => e.toString().split('.').last == json['state'],
              orElse: () => IncidentState.todo,
            ),
      reportDate: json['reportDate'] != null 
          ? DateTime.parse(json['reportDate'] as String)
          : DateTime.now(),
      resolveDate: json['resolveDate'] != null 
          ? DateTime.parse(json['resolveDate'] as String)
          : null,
      apartmentId: json['apartmentId'] as String? ?? '',
      companyId: json['companyId'] as String? ?? '',
      operatorId: json['operatorId'] as String? ?? '',
    );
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
