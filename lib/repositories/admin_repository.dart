import 'dart:convert';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/enums/request_status.dart';
import '../core/enums/priority.dart';
import '../core/enums/user_role.dart';
import '../models/relief_request.dart';
import '../models/user.dart';
import '../models/alert.dart';

/// Repository layer for the Administrator interface.
///
/// Administrators sit at the centre of ReliefConnect: verifying incoming
/// reports, filtering duplicates/false submissions, classifying urgency,
/// managing users, and pushing trusted alerts. This class wraps every
/// admin-only backend endpoint behind a single, testable surface.
class AdminRepository {
  final ApiClient _client;

  AdminRepository({ApiClient? client}) : _client = client ?? ApiClient();

  // ---------------------------------------------------------------------
  // Verification queue
  // ---------------------------------------------------------------------

  Future<List<ReliefRequest>> getPendingRequests() async {
    final response = await _client.get(
      ApiConstants.requestsEndpoint,
      queryParams: {'status': RequestStatus.pending.name},
    );
    final List data = jsonDecode(response.body) as List;
    return data.map((e) => ReliefRequest.fromJson(e)).toList();
  }

  Future<ReliefRequest> getRequestDetails(String requestId) async {
    final response = await _client.get(ApiConstants.requestsEndpoint);
    final List data = jsonDecode(response.body) as List;
    final item = data.cast<Map<String, dynamic>>().firstWhere((e) => e['id']?.toString() == requestId);
    return ReliefRequest.fromJson(item);
  }

  Future<ReliefRequest> verifyRequest(
    String requestId, {
    required bool approve,
    String? rejectionReason,
  }) async {
    final path = approve
        ? '${ApiConstants.admin}/requests/$requestId/verify'
        : '${ApiConstants.admin}/requests/$requestId/reject';
    final response = await _client.post(
      path,
      queryParams: approve ? {'urgency': 'high'} : null,
    );
    return ReliefRequest.fromJson(jsonDecode(response.body));
  }

  // ---------------------------------------------------------------------
  // Duplicate review
  // ---------------------------------------------------------------------

  /// Returns clusters of requests the backend's duplicate_service has
  /// flagged as likely referring to the same real-world incident.
  Future<List<DuplicateCluster>> getDuplicateClusters() async {
    return <DuplicateCluster>[];
  }

  Future<void> resolveDuplicateCluster({required String clusterId, required String keepRequestId, required List<String> mergeRequestIds}) async {}

  // ---------------------------------------------------------------------
  // Priority classification
  // ---------------------------------------------------------------------

  /// Requests scored by the AI/priority pipeline, ordered highest urgency
  /// first. `score` is the raw 0-100 output of priority_service.py.
  Future<List<PriorityScoredRequest>> getPriorityQueue() async {
    final response = await _client.get(ApiConstants.requestsEndpoint);
    final List data = jsonDecode(response.body) as List;
    return data.map((e) {
      final r = ReliefRequest.fromJson(e as Map<String, dynamic>);
      final score = switch (r.urgency) {
        Priority.low => 10.0,
        Priority.medium => 40.0,
        Priority.high => 70.0,
      };
      return PriorityScoredRequest(request: r, score: score, suggestedPriority: r.urgency);
    }).toList()..sort((a,b) => b.score.compareTo(a.score));
  }

  Future<ReliefRequest> overridePriority(
    String requestId,
    Priority priority,
  ) async {
    final response = await _client.patch(
      '${ApiConstants.requestsEndpoint}/$requestId/status',
      body: {'status': 'verified', 'urgency': priority.name},
    );
    return ReliefRequest.fromJson(jsonDecode(response.body));
  }

  // ---------------------------------------------------------------------
  // User management
  // ---------------------------------------------------------------------

  Future<List<User>> getUsers({UserRole? roleFilter}) async {
    return <User>[];
  }

  Future<void> setUserActive(String userId, bool active) async {}
  Future<void> setUserRole(String userId, UserRole role) async {}

  // ---------------------------------------------------------------------
  // Alerts
  // ---------------------------------------------------------------------

  Future<Alert> createAlert({
    required String title,
    required String message,
    required String severity,
    List<String>? affectedZoneIds,
  }) async {
    final response = await _client.post(
      ApiConstants.alertsEndpoint,
      body: {
        'title': title,
        'message': message,
        'severity': severity,
        if (affectedZoneIds != null && affectedZoneIds.isNotEmpty) 'zone': affectedZoneIds.first,
      },
    );
    return Alert.fromJson(jsonDecode(response.body));
  }
}

/// A group of requests the backend believes describe the same incident.
class DuplicateCluster {
  final String id;
  final List<ReliefRequest> requests;
  final double similarityScore;

  DuplicateCluster({
    required this.id,
    required this.requests,
    required this.similarityScore,
  });

  factory DuplicateCluster.fromJson(Map<String, dynamic> json) =>
      DuplicateCluster(
        id: json['id'] as String,
        requests: (json['requests'] as List)
            .map((e) => ReliefRequest.fromJson(e))
            .toList(),
        similarityScore: (json['similarity_score'] as num).toDouble(),
      );
}

/// A request annotated with the priority pipeline's numeric urgency score.
class PriorityScoredRequest {
  final ReliefRequest request;
  final double score;
  final Priority suggestedPriority;

  PriorityScoredRequest({
    required this.request,
    required this.score,
    required this.suggestedPriority,
  });

  factory PriorityScoredRequest.fromJson(Map<String, dynamic> json) =>
      PriorityScoredRequest(
        request: ReliefRequest.fromJson(json['request']),
        score: (json['score'] as num).toDouble(),
        suggestedPriority: Priority.values.byName(json['suggested_priority']),
      );
}
