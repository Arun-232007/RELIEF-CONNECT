import 'package:flutter/foundation.dart';
import '../../database/app_database.dart';
import '../../database/database_provider.dart';
import '../../models/relief_request.dart' as model;
import '../../core/enums/priority.dart';
import '../../core/enums/request_status.dart';
import '../../repositories/relief_request_repository.dart';
import '../../services/api_service.dart';

class RequestProvider extends ChangeNotifier {
  RequestProvider({ApiService? apiService, AppDatabase? database})
      : _apiService = apiService ?? ApiService(),
        _repository = ReliefRequestRepository(database: database ?? DatabaseProvider.instance);

  final ApiService _apiService;
  final ReliefRequestRepository _repository;

  final List<Map<String, String>> _requests = [];
  List<Map<String, String>> get requests => List.unmodifiable(_requests);

  Future<void> loadLocalRequests() async {
    final local = await _repository.getLocalRequests();
    _requests
      ..clear()
      ..addAll(local.map((r) => {
        'id': r.id,
        'name': r.reportedBy ?? 'ReliefConnect User',
        'type': '${r.category[0].toUpperCase()}${r.category.substring(1)} Assistance',
        'description': r.description ?? '',
        'location': r.pincode ?? 'GPS location',
        'priority': r.urgency.isEmpty
    ? 'Unknown'
    : r.urgency[0].toUpperCase() + r.urgency.substring(1),

'status': r.status == 'in_progress'
    ? 'In Progress'
    : (r.status.isEmpty
        ? 'Unknown'
        : r.status[0].toUpperCase() + r.status.substring(1)),
        'date': 'Today',
      }));
    notifyListeners();
  }

  Future<bool> addRequest({
    required String name,
    required String location,
    required String type,
    required String priority,
    required String description,
  }) async {
    final category = switch (type.toLowerCase()) {
      'medical' => 'medicine',
      'food' => 'food',
      'shelter' => 'shelter',
      'volunteer' => 'transport',
      'emergency' => 'rescue',
      _ => 'water',
    };
    final urgency = switch (priority.toLowerCase()) {
      'high' => Priority.high,
      'low' => Priority.low,
      _ => Priority.medium,
    };
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final request = model.ReliefRequest(
      id: id,
      category: category,
      description: description,
      latitude: 11.0168,
      longitude: 76.9667,
      pincode: '641001',
      photoUrl: null,
      status: RequestStatus.pending,
      urgency: urgency,
      source: 'app',
      createdAt: DateTime.now(),
    );

    final sent = await _apiService.createReliefRequest(request.toCreateJson());
    if (!sent) {
      await _repository.createOfflineRequest(request);
    }

    _requests.insert(0, {
      'id': id,
      'name': name,
      'type': '$type Assistance',
      'description': description,
      'location': location,
      'priority': priority,
      'status': 'Pending',
      'date': 'Today',
    });
    notifyListeners();
    return sent;
  }

  bool acceptRequest(String id) => updateStatus(id, 'Accepted');

  bool updateStatus(String id, String status) {
    final index = _requests.indexWhere((r) => r['id'] == id);
    if (index == -1) return false;
    _requests[index]['status'] = status;
    notifyListeners();
    return true;
  }

  Map<String, String>? getRequestById(String id) {
    for (final r in _requests) { if (r['id'] == id) return r; }
    return null;
  }
}
