import 'package:go_router/go_router.dart';
import 'package:realstatemanager/domain/models/models.dart';
import 'package:realstatemanager/presentation/screens/screens.dart';

/// Main application router configuration using GoRouter
/// Defines all the routes and navigation paths for the application
final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    // Authentication routes
    GoRoute(
      name: LoginScreen.name,
      path: '/login',
      builder:(context, state) => LoginScreen(),
    ),
    GoRoute(
      name: SignupScreen.name,
      path: '/signup',
      builder:(context, state) => SignupScreen(),
    ),
    
    // Main application routes
    GoRoute(
      name: HomeScreen.name,
      path: '/home',
      builder:(context, state) => HomeScreen(),
    ),
    GoRoute(
      name: ConfigScreen.name,
      path: '/config',
      builder:(context, state) => ConfigScreen(),
    ),
    
    // Profile management routes
    GoRoute(
      name: ProfileScreen.name,
      path: '/profile',
      builder:(context, state) => ProfileScreen(),
    ),
    GoRoute(
      name: EditProfileScreen.name,
      path: '/edit-profile',
      builder:(context, state) => EditProfileScreen(),
    ),
    
    // Incident management routes
    GoRoute(
      name: IncidentFormScreen.name,
      path: '/incident-form',
      builder:(context, state) => IncidentFormScreen(),
    ),
    GoRoute(
      name: IncidentDetailScreen.name,
      path: '/incident-detail',
      builder:(context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return IncidentDetailScreen(
          incident: extra['incident'] as Incident,
          apartmentName: extra['apartmentName'] as String,
        );
      },
    ),
    
    // Apartment management routes
    GoRoute(
      name: AddApartmentScreen.name,
      path: '/add-apartment',
      builder:(context, state) => const AddApartmentScreen(),
    ),
  ],
);