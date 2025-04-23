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


// ---------------------------
// DATOS SIMULADOS
// ---------------------------

final List<User> mockUsers = [
  User(userId: 1, nombre: "Carlos Pérez", email: "carlos@ejemplo.com", tipoUsuario: "propietario"),   // mockUser[0]
  User(userId: 2, nombre: "FixIt Co.", email: "empresa@fixit.com", tipoUsuario: "empresa"),           // mockUser[1]
  User(userId: 3, nombre: "Lucía Gallud", email: "lucia@fixit.com", tipoUsuario: "propietario"),      // mockUser[2]
  User(userId: 4, nombre: "Pepe Gil", email: "pepe@fixit.com", tipoUsuario: "operario"),              // mockUser[3]
];

final List<Owner> mockOwners = [
  Owner(propietarioId: 1, direccion: "Calle Sol 123", telefono: "600123456"),
  Owner(propietarioId: 3, direccion: "Calle Pintor Pedro Camacho", telefono: "600533436"),
];

final List<MaintenanceCompany> mockCompanies = [
  MaintenanceCompany(empresaId: 2, nombreEmpresa: "FixIt Co.", direccion: "Av. Técnica 45", telefono: "911223344"),
];

final List<Operator> mockOperators = [
  Operator(operarioId: 4, empresaId: 2, nombre: "Pepe Gil", telefono: "644112233"),
];

final List<Apartment> mockApartments = [
  Apartment(pisoId: 1, propietarioId: 1, apodo: "Piso Sol", direccion: "Calle Sol 123, 2B", tipoAlquiler: "largo_plazo"),
  Apartment(pisoId: 2, propietarioId: 1, apodo: "Piso Luna", direccion: "Calle Luna 5, 1A", tipoAlquiler: "corto_plazo"),
  Apartment(pisoId: 3, propietarioId: 3, apodo: "Piso Ciudad Elegida", direccion: "Calle Pintor Pedro Camacho", tipoAlquiler: "corto_plazo"),
];

final List<Incident> mockIncidents = [
  Incident(
    incidenciaId: 1,
    pisoId: 1,
    descripcion: "La persiana no baja",
    estado: "pendiente",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 1, // Carlos Pérez
  ),
  Incident(
    incidenciaId: 2,
    pisoId: 2,
    descripcion: "Fuga de agua en el baño",
    estado: "trabajando",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 1,
  ),

  Incident(
    incidenciaId: 3,
    pisoId: 3,
    descripcion: "La puerta no abre",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  Incident(
    incidenciaId: 4,
    pisoId: 3,
    descripcion: "El baño no funciona",
    estado: "trabajando",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
  Incident(
    incidenciaId: 5,
    pisoId: 3,
    descripcion: "La puerta no abre",
    estado: "pendiente",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  Incident(
    incidenciaId: 6,
    pisoId: 3,
    descripcion: "El baño no funciona",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
  Incident(
    incidenciaId: 7,
    pisoId: 3,
    descripcion: "La puerta no abre",
    estado: "pendiente",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  Incident(
    incidenciaId: 8,
    pisoId: 3,
    descripcion: "El baño no funciona",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
];

