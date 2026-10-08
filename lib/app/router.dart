import 'package:flutter/material.dart';
import 'startup_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/affected_person/home_screen.dart';
import '../features/affected_person/request_help_screen.dart';
import '../features/affected_person/my_requests.dart';
import '../features/affected_person/request_details.dart';
import '../features/volunteer/volunteer_home.dart';
import '../features/volunteer/nearby_requests.dart';
import '../features/volunteer/my_tasks.dart';
import '../features/volunteer/task_details.dart';
import '../features/profile/profile_screen.dart';
import '../features/admin/admin_home.dart';
import '../features/ngo/ngo_home.dart';
import '../features/alerts/alerts_screen.dart';
import '../features/map/disaster_map.dart';
import '../repositories/alert_repository.dart';
import '../core/models/affected_zone.dart';
import '../core/models/blocked_road.dart';
import '../core/models/hospital.dart';
import '../core/models/relief_centre.dart';
import '../core/models/shelter.dart';
import '../core/models/relief_request.dart' as map_model;

class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    '/startup': (_) => const StartupScreen(),
    '/login': (_) => const LoginScreen(),
    '/register': (_) => const RegisterScreen(),
    '/forgot-password': (_) => const ForgotPasswordScreen(),
    '/': (_) => const AffectedPersonHomeScreen(),
    '/affected-home': (_) => const AffectedPersonHomeScreen(),
    '/request-help': (_) => const RequestHelpScreen(),
    '/my-requests': (_) => const MyRequestsScreen(),
    '/request-details': (_) => const RequestDetailsScreen(),
    '/volunteer-home': (_) => const VolunteerHome(),
    '/nearby-requests': (_) => const NearbyRequestsScreen(),
    '/my-tasks': (_) => const MyTasksScreen(),
    '/task-details': (_) => const TaskDetailsScreen(),
    '/profile': (_) => const ProfileScreen(),
    '/admin-home': (_) => const AdminHome(),
    '/ngo-home': (_) => const NgoHome(),
    '/alerts': (_) => AlertsScreen(repository: AlertRepository(baseUrl: 'http://10.193.88.65:8000')),
    '/map': (_) => const _DemoMapScreen(),
  };
}

class _DemoMapScreen extends StatelessWidget {
  const _DemoMapScreen();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: _MapLoader()));
  }
}

class _MapLoader extends StatelessWidget {
  const _MapLoader();
  @override
  Widget build(BuildContext context) {
    return DisasterMap(
      requests: const <map_model.ReliefRequest>[],
      shelters: const <Shelter>[],
      hospitals: const <Hospital>[],
      reliefCentres: const <ReliefCentre>[],
      affectedZones: const <AffectedZone>[],
      blockedRoads: const <BlockedRoad>[],
      isLoading: false,
      errorMessage: null,
      onRetry: null,
    );
  }
}
