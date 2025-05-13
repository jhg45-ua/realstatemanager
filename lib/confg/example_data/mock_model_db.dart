// ---------------------------
// MODELOS
// ---------------------------

class MockUser {
  final int userId;
  final String nombre;
  final String email;
  final String tipoUsuario;

  MockUser({
    required this.userId,
    required this.nombre,
    required this.email,
    required this.tipoUsuario,
  });
}

class MockOwner {
  final int propietarioId;
  final String direccion;
  final String telefono;

  MockOwner({
    required this.propietarioId,
    required this.direccion,
    required this.telefono,
  });
}

class MockMaintenanceCompany {
  final int empresaId;
  final String nombreEmpresa;
  final String direccion;
  final String telefono;

  MockMaintenanceCompany({
    required this.empresaId,
    required this.nombreEmpresa,
    required this.direccion,
    required this.telefono,
  });
}

class MockOperator {
  final int operarioId;
  final int empresaId;
  final String nombre;
  final String telefono;

  MockOperator({
    required this.operarioId,
    required this.empresaId,
    required this.nombre,
    required this.telefono,
  });
}

class MockApartment {
  final int pisoId;
  final int propietarioId;
  final String apodo;
  final String direccion;
  final String tipoAlquiler;

  MockApartment({
    required this.pisoId,
    required this.propietarioId,
    required this.apodo,
    required this.direccion,
    required this.tipoAlquiler,
  });
}

class MockIncident {
  final int incidenciaId;
  final int pisoId;
  final String descripcion;
  final String estado;
  final DateTime fechaReporte;
  final DateTime? fechaResolucion;
  final int? empresaId;
  final int? operarioId;
  final int reportadoPorId; // NUEVO

  MockIncident({
    required this.incidenciaId,
    required this.pisoId,
    required this.descripcion,
    required this.estado,
    required this.fechaReporte,
    this.fechaResolucion,
    this.empresaId,
    this.operarioId,
    required this.reportadoPorId, // NUEVO
  });
}