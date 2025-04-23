// ---------------------------
// MODELOS
// ---------------------------

class User {
  final int userId;
  final String nombre;
  final String email;
  final String tipoUsuario;

  User({
    required this.userId,
    required this.nombre,
    required this.email,
    required this.tipoUsuario,
  });
}

class Owner {
  final int propietarioId;
  final String direccion;
  final String telefono;

  Owner({
    required this.propietarioId,
    required this.direccion,
    required this.telefono,
  });
}

class MaintenanceCompany {
  final int empresaId;
  final String nombreEmpresa;
  final String direccion;
  final String telefono;

  MaintenanceCompany({
    required this.empresaId,
    required this.nombreEmpresa,
    required this.direccion,
    required this.telefono,
  });
}

class Operator {
  final int operarioId;
  final int empresaId;
  final String nombre;
  final String telefono;

  Operator({
    required this.operarioId,
    required this.empresaId,
    required this.nombre,
    required this.telefono,
  });
}

class Apartment {
  final int pisoId;
  final int propietarioId;
  final String apodo;
  final String direccion;
  final String tipoAlquiler;

  Apartment({
    required this.pisoId,
    required this.propietarioId,
    required this.apodo,
    required this.direccion,
    required this.tipoAlquiler,
  });
}

class Incident {
  final int incidenciaId;
  final int pisoId;
  final String descripcion;
  final String estado;
  final DateTime fechaReporte;
  final DateTime? fechaResolucion;
  final int? empresaId;
  final int? operarioId;
  final int reportadoPorId; // NUEVO

  Incident({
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