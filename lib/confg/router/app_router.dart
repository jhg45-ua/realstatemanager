import 'package:go_router/go_router.dart';
import 'package:realstatemanager/presentation/screens/screens.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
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
    GoRoute(
      name: IncidentsScreen.name,
      path: '/incidents',
      builder:(context, state) => IncidentsScreen(),
    ),
    // GoRoute(
    //   name: IncidentListScreen.name,
    //   path: '/incident-list',
    //   builder:(context, state) => IncidentListScreen(),
    // ),
    GoRoute(
      name: AddApartmentScreen.name,
      path: '/add-apartment',
      builder:(context, state) => const AddApartmentScreen(),
    ),
  ],
);