# Plan de Desarrollo de Aplicación con Flutter y Appwrite

## 1. Idea General del Proyecto

La aplicación permitirá a propietarios de pisos (tanto de alquileres normales como turísticos) comunicarse con empresas de mantenimiento para gestionar incidencias. Los propietarios podrán reportar problemas (como persianas rotas o duchas que no funcionan) y las empresas, a través de sus operarios, podrán responder y actualizar el estado de estas incidencias asignando tareas específicas a cada operario.

---

## 2. Planificación

### Requisitos Funcionales

#### Propietarios:
- Registro e inicio de sesión.
- Registrar incidencias con descripción, fotos y nivel de prioridad.
- Ver respuestas y estado de sus incidencias.

#### Empresas de Mantenimiento:
- Registro e inicio de sesión.
- Visualizar incidencias de sus clientes.
- Asignar incidencias a operarios dentro de la compañía.
- Responder y actualizar el estado de las incidencias.

#### Operarios:
- Registro o asignación interna (según flujo definido por la empresa).
- Visualizar tareas (incidencias) asignadas.
- Actualizar el estado de la tarea y agregar comentarios o evidencias (fotos, notas).

#### Ambos:
- Notificaciones en tiempo real para cambios de estado o nuevas incidencias.

### Requisitos No Funcionales

- **Multiplataforma**: Funcional en Android, iOS y Web.
- **Escalable**: Capaz de manejar múltiples empresas, propietarios y operarios.
- **Seguridad**: Roles bien definidos y datos protegidos.

---

## 3. Stack Tecnológico

### Frontend (Aplicación Móvil)

- **Flutter**: Desarrollo multiplataforma eficiente con una interfaz nativa.
- **Dart**: Lenguaje de programación optimizado para aplicaciones móviles.

### Backend (Con Appwrite)

- **Appwrite**: Ofrece autenticación, base de datos, almacenamiento de archivos y notificaciones en tiempo real integradas.
  - **Autenticación**: Registro e inicio de sesión con roles (propietarios, empresas y operarios).
  - **Base de Datos**: Document-based, ideal para gestionar incidencias, usuarios, empresas y operarios.
  - **Realtime**: Notificaciones en tiempo real de actualizaciones en las incidencias.
  - **Almacenamiento**: Para imágenes de incidencias (por ejemplo, fotos del problema).

---

## 4. Arquitectura de la App

### Usuarios y Roles

- **Propietarios**:
  - Pueden reportar incidencias, ver su estado y recibir notificaciones.
- **Empresas**:
  - Pueden ver las incidencias de sus clientes, asignarlas a operarios, actualizarlas y comunicarse con ellos.
- **Operarios**:
  - Integrados dentro de la estructura de la empresa de mantenimiento.
  - Reciben tareas asignadas y actualizan el estado de las incidencias a medida que avanzan en las reparaciones.
- **Roles y Permisos**:
  - Usa el sistema de permisos de Appwrite para diferenciar accesos y acciones entre propietarios, empresas y operarios.

### Gestión de Incidencias

- **Incidencias** cuentan con los siguientes campos:
  - Descripción.
  - Foto opcional.
  - Estado (nueva, en proceso, resuelta).
  - Fecha de creación y última actualización.
  - **Operario asignado**: Identificador del operario que se encargará de la tarea.
- **Relaciones**:
  - Propietarios → Empresas → Operarios → Incidencias.

### Flujo de Notificaciones

- Cuando un propietario crea una incidencia, la empresa asignada recibe una notificación.
- La empresa asigna la incidencia a un operario, quien también recibe una notificación.
- Cuando el operario responde o actualiza el estado, tanto la empresa como el propietario reciben una notificación.

---

## 5. Fases del Desarrollo

### Fase 1: Configuración del Proyecto

#### Instalación de Flutter y Configuración Inicial

1. Instala Flutter siguiendo la guía oficial en [flutter.dev](https://flutter.dev/docs/get-started/install).
2. Verifica la instalación con:
   ```bash
   flutter doctor
