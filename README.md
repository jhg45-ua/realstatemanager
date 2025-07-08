# Gestión de Incidencias - Aplicación Multiplataforma

Este proyecto es una aplicación multiplataforma desarrollada con **Flutter** y **Appwrite**, diseñada para simplificar la comunicación entre propietarios de pisos y empresas de mantenimiento. Los propietarios pueden reportar incidencias (como problemas con persianas o duchas) y las empresas pueden gestionar estas incidencias, proporcionando respuestas y actualizando su estado.

---

## Características Principales
### Para Propietarios:
- Registro e inicio de sesión.
- Creación de incidencias con descripción, fotos y nivel de prioridad.
- Consulta del estado de sus incidencias.
- Recepción de notificaciones en tiempo real.

### Para Empresas de Mantenimiento:
- Registro e inicio de sesión.
- Visualización de las incidencias reportadas por los propietarios.
- Respuesta a incidencias y actualización de su estado.
- Notificaciones en tiempo real cuando se crea o actualiza una incidencia.

---

## Tecnologías Utilizadas
### Frontend:
- **Flutter**: Desarrollo multiplataforma eficiente con una interfaz nativa.
- **Dart**: Lenguaje de programación optimizado para aplicaciones móviles.

### Backend:
- **Appwrite**: Plataforma para gestionar autenticación, base de datos, almacenamiento de archivos y notificaciones en tiempo real.

### Infraestructura:
- **Docker**: Para el despliegue de Appwrite localmente o en la nube.

---

## Configuración del Proyecto
### 1. Requisitos previos
- Flutter instalado en tu sistema. Puedes seguir la guía de instalación en [flutter.dev](https://flutter.dev/docs/get-started/install).
- Docker instalado (si planeas usar Appwrite localmente).

### 2. Instalación
1. Clona este repositorio:
   ```bash
   git clone https://github.com/usuario/RealStateManager.git
   cd RealStateManager
   ```
2. Instala las dependencias:
   ```bash
   flutter pub get
   ```
3. Configura el proyecto en Appwrite:
   - Crea un nuevo proyecto en el panel de control de Appwrite.
   - Configura colecciones para usuarios, empresas e incidencias.
   - Obtén el `project_id` y el endpoint de tu servidor Appwrite.

4. Configura las variables de entorno:
   - Crea un archivo `.env` en la raíz del proyecto y añade:
     ```env
     APPWRITE_ENDPOINT=http://localhost/v1
     APPWRITE_PROJECT_ID=your_project_id
     ```

5. Inicia el proyecto:
   ```bash
   flutter run
   ```

---

## Estructura del Proyecto
```plaintext
realstatemanager/
├── lib/                                # Código fuente principal de la app
│   ├── confg/                          # Configuración global de la aplicación
│   │   ├── appwrite_provider.dart      # Configuración de Appwrite
│   │   ├── logging_config.dart         # Configuración de logging
│   │   ├── router/                     # Navegación y rutas
│   │   │   └── app_router.dart         # Configuración de rutas
│   │   ├── theme/                      # Tema de la aplicación
│   │   │   └── app_theme.dart          # Configuración del tema
│   │   └── example_data/               # Datos de ejemplo y mock
│   │       ├── mock_data_db.dart       # Datos mock para la base de datos
│   │       ├── mock_db.dart            # Base de datos mock
│   │       └── mock_model_db.dart      # Modelos mock
│   │
│   ├── data/                           # Capa de datos
│   │   └── repositories/               # Implementaciones de repositorios
│   │       ├── auth_repository_impl.dart
│   │       ├── db_repository_impl.dart
│   │       └── users_repository_impl.dart
│   │
│   ├── domain/                         # Capa de dominio
│   │   ├── models/                     # Modelos de dominio
│   │   │   ├── apartment.dart          # Modelo de apartamento
│   │   │   ├── incident.dart           # Modelo de incidencia
│   │   │   ├── maintenance_company.dart # Modelo de empresa de mantenimiento
│   │   │   ├── model_relationships.dart # Relaciones entre modelos
│   │   │   ├── models.dart             # Exportación de modelos
│   │   │   ├── operator.dart           # Modelo de operador
│   │   │   ├── owner.dart              # Modelo de propietario
│   │   │   └── user.dart               # Modelo de usuario
│   │   ├── repositories/               # Contratos de repositorios
│   │   │   ├── auth_repository.dart    # Repositorio de autenticación
│   │   │   ├── db_repository.dart      # Repositorio de base de datos
│   │   │   └── users_repository.dart   # Repositorio de usuarios
│   │   └── usecases/                   # Casos de uso
│   │       ├── auth/                   # Casos de uso de autenticación
│   │       ├── db/                     # Casos de uso de base de datos
│   │       └── usecases.dart           # Exportación de casos de uso
│   │
│   ├── presentation/                   # Capa de presentación
│   │   ├── controllers/                # Controladores de lógica de UI
│   │   │   ├── auth/                   # Controladores de autenticación
│   │   │   ├── profile/                # Controladores de perfil
│   │   │   └── controllers.dart        # Exportación de controladores
│   │   ├── providers/                  # Providers de estado
│   │   │   ├── auth_provider.dart      # Provider de autenticación
│   │   │   ├── db_provider.dart        # Provider de base de datos
│   │   │   ├── providers.dart          # Exportación de providers
│   │   │   ├── theme_providers.dart    # Provider de tema
│   │   │   └── users_provider.dart     # Provider de usuarios
│   │   ├── screens/                    # Pantallas de la aplicación
│   │   │   ├── auth/                   # Pantallas de autenticación
│   │   │   ├── config/                 # Pantallas de configuración
│   │   │   ├── home/                   # Pantalla principal
│   │   │   ├── incidents/              # Pantallas de incidencias
│   │   │   ├── profile/                # Pantallas de perfil
│   │   │   └── screens.dart            # Exportación de pantallas
│   │   ├── widgets/                    # Widgets reutilizables
│   │   │   ├── custom_appbar.dart      # AppBar personalizado
│   │   │   ├── custom_navigationbar.dart # Barra de navegación personalizada
│   │   │   ├── custom_snackbar.dart    # SnackBar personalizado
│   │   │   ├── loading_button.dart     # Botón con loading
│   │   │   ├── unfocus_on_tap.dart     # Widget para quitar focus
│   │   │   ├── user_type_selection_dialog.dart # Diálogo de selección de tipo de usuario
│   │   │   └── widgets.dart            # Exportación de widgets
│   │   └── utils/                      # Utilidades de presentación
│   │
│   └── main.dart                       # Punto de entrada de la aplicación
│
├── assets/                             # Recursos como imágenes y fuentes
│   └── images/                         # Imágenes de la aplicación
│       ├── logo-color-fixflats-light.png
│       └── PANTALLA-APP.png
├── android/                            # Configuración para Android
├── ios/                                # Configuración para iOS
├── web/                                # Configuración para Web
├── windows/                            # Configuración para Windows
├── linux/                              # Configuración para Linux
├── macos/                              # Configuración para macOS
├── test/                               # Pruebas unitarias y de integración
├── pubspec.yaml                        # Configuración y dependencias del proyecto
└── README.md                           # Documentación del proyecto
```
## Ejemplo de Integración con Appwrite
### Registrar una incidencia
```dart
import 'package:appwrite/appwrite.dart';

final client = Client()
  ..setEndpoint('http://localhost/v1')
  ..setProject('your_project_id');

final databases = Databases(client);

await databases.createDocument(
  databaseId: 'DATABASE_ID',
  collectionId: 'COLLECTION_ID',
  documentId: 'unique()',
  data: {
    'descripcion': "Ducha rota",
    'estado': "nueva",
    'propietario_id': "USER_ID",
    'empresa_id': "EMPRESA_ID",
  },
);
```

### Notificaciones en tiempo real
```dart
final realtime = Realtime(client);

realtime.subscribe(['collections.INCIDENCIAS.documents'], (response) {
  print('Notificación: ${response.payload}');
});
```

---

## Próximos Pasos
- Mejorar la interfaz de usuario.
- Añadir soporte para múltiples idiomas.
- Optimizar el sistema de notificaciones.

---

## Contribuciones
¡Las contribuciones son bienvenidas! Por favor, abre un issue o un pull request para cualquier mejora o corrección.

---

## Licencia
Este proyecto está licenciado bajo la [MIT License](LICENSE).