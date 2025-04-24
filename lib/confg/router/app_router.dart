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
<<<<<<< HEAD
=======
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
>>>>>>> master
  ]
);