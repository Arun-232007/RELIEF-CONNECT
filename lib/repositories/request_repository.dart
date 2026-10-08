class RequestRepository {
  static final List<Map<String, dynamic>> _requests = [];

  static List<Map<String, dynamic>> getRequests() {
    return _requests
        .map((request) => Map<String, dynamic>.from(request))
        .toList();
  }

  static Map<String, dynamic> createRequest({
    required String helpType,
    required String location,
    required String description,
    String priority = 'Medium',
    String? name,
  }) {
    final now = DateTime.now();

    final String id = 'RC-${now.millisecondsSinceEpoch}';

    final request = <String, dynamic>{
      'id': id,
      'name': name ?? 'ReliefConnect User',
      'helpType': helpType,
      'type': helpType,
      'location': location,
      'description': description,
      'priority': priority,
      'status': 'Pending',
      'date': 'Today',
      'createdAt': now,
    };

    _requests.insert(0, request);

    return Map<String, dynamic>.from(request);
  }

  static Map<String, dynamic>? getLatestRequest() {
    if (_requests.isEmpty) {
      return null;
    }

    return Map<String, dynamic>.from(_requests.first);
  }

  static Map<String, dynamic>? getRequestById(String id) {
    for (final request in _requests) {
      if (request['id']?.toString() == id) {
        return Map<String, dynamic>.from(request);
      }
    }

    return null;
  }

  static bool updateStatus({required String id, required String status}) {
    final index = _requests.indexWhere(
      (request) => request['id']?.toString() == id,
    );

    if (index == -1) {
      return false;
    }

    _requests[index]['status'] = status;

    return true;
  }

  static bool acceptRequest(String id) {
    return updateStatus(id: id, status: 'Accepted');
  }

  static bool completeRequest(String id) {
    return updateStatus(id: id, status: 'Completed');
  }

  static bool rejectRequest(String id) {
    return updateStatus(id: id, status: 'Rejected');
  }

  static void clearRequests() {
    _requests.clear();
  }
}
