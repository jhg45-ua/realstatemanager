import 'package:realstatemanager/confg/example_data/mock_db.dart';
// ---------------------------
// DATOS SIMULADOS
// ---------------------------

final List<MockUser> mockUsers = [
  MockUser(userId: 1, nombre: "Carlos Pérez", email: "carlos@ejemplo.com", tipoUsuario: "propietario"),   // MockUser[0]
  MockUser(userId: 2, nombre: "FixIt Co.", email: "empresa@fixit.com", tipoUsuario: "empresa"),           // MockUser[1]
  MockUser(userId: 3, nombre: "Lucía Gallud", email: "lucia@fixit.com", tipoUsuario: "propietario"),      // MockUser[2]
  MockUser(userId: 4, nombre: "Pepe Gil", email: "pepe@fixit.com", tipoUsuario: "operario"),              // MockUser[3]
];

final List<MockOwner> mockMockOwners = [
  MockOwner(propietarioId: 1, direccion: "Calle Sol 123", telefono: "600123456"),
  MockOwner(propietarioId: 3, direccion: "Calle Pintor Pedro Camacho", telefono: "600533436"),
];

final List<MockMaintenanceCompany> mockCompanies = [
  MockMaintenanceCompany(empresaId: 2, nombreEmpresa: "FixIt Co.", direccion: "Av. Técnica 45", telefono: "911223344"),
];

final List<MockOperator> mockMockOperators = [
  MockOperator(operarioId: 4, empresaId: 2, nombre: "Pepe Gil", telefono: "644112233"),
];

final List<MockApartment> mockMockApartments = [
  MockApartment(pisoId: 1, propietarioId: 1, apodo: "Piso Sol", direccion: "Calle Sol 123, 2B", tipoAlquiler: "largo_plazo"),
  MockApartment(pisoId: 2, propietarioId: 1, apodo: "Piso Luna", direccion: "Calle Luna 5, 1A", tipoAlquiler: "corto_plazo"),
  MockApartment(pisoId: 3, propietarioId: 3, apodo: "Piso Ciudad Elegida", direccion: "Calle Pintor Pedro Camacho", tipoAlquiler: "corto_plazo"),
];

final List<MockIncident> mockMockIncidents = [
  MockIncident(
    incidenciaId: 1,
    pisoId: 1,
    descripcion: "La persiana no baja",
    estado: "pendiente",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 1, // Carlos Pérez
  ),
  MockIncident(
    incidenciaId: 2,
    pisoId: 2,
    descripcion: "Fuga de agua en el baño",
    estado: "trabajando",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 1,
  ),

  MockIncident(
    incidenciaId: 3,
    pisoId: 3,
    descripcion: "La puerta no abre",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  MockIncident(
    incidenciaId: 4,
    pisoId: 2,
    descripcion: "El baño no funciona",
    estado: "trabajando",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
  MockIncident(
    incidenciaId: 5,
    pisoId: 1,
    descripcion: "La tele esta rota",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  MockIncident(
    incidenciaId: 6,
    pisoId: 3,
    descripcion: "El grifo no funciona",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
  MockIncident(
    incidenciaId: 7,
    pisoId: 3,
    descripcion: "La ventana del cuarto no abre",
    estado: "pendiente",
    fechaReporte: DateTime.now().subtract(Duration(days: 1)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3, // Lucia Gallud
  ),
  MockIncident(
    incidenciaId: 8,
    pisoId: 3,
    descripcion: "La cerradura se atasca",
    estado: "resuelto",
    fechaReporte: DateTime.now().subtract(Duration(days: 3)),
    empresaId: 2,
    operarioId: 3,
    reportadoPorId: 3,
  ),
];

