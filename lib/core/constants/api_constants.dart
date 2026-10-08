class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000';
  static const String register = '$baseUrl/api/auth/register';
  static const String login = '$baseUrl/api/auth/login';
  static const String requests = '$baseUrl/api/requests';
  static const String volunteers = '$baseUrl/api/volunteers';
  static const String admin = '$baseUrl/api/admin';
  static const String locations = '$baseUrl/api/locations';
  static const String alerts = '$baseUrl/api/alerts';
  static const String notifications = '$baseUrl/api/notifications';
  static const String syncBatch = '$baseUrl/api/sync/batch';

  static const String requestsEndpoint = '/api/requests';
  static const String alertsEndpoint = '/api/alerts';
  static const String adminUsersEndpoint = '/api/admin/users';
  static const String duplicatesEndpoint = '/api/admin/duplicates';
  static const String priorityQueueEndpoint = '/api/admin/priority-queue';
  static const String ngoResourcesEndpoint = '/api/ngos/resources';
  static const String allocationsEndpoint = '/api/ngos/allocations';
}
