import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/relief_request.dart';
import '../models/assignment.dart';

/// Repository layer for the NGO coordination view.
///
/// Responsible for:
///  - fetching verified requests relevant to an NGO
///  - reading / updating resource inventory (food, water, medicine, shelter kits)
///  - creating and tracking resource-allocation records against requests
///
/// Falls back to the local (offline) cache via [ApiClient] when the device
/// has no connectivity, and queues writes for the sync engine.
class NgoRepository {
  final ApiClient _client;

  NgoRepository({ApiClient? client}) : _client = client ?? ApiClient();

  /// All requests that have passed admin verification and are relevant
  /// to NGOs (i.e. not simple single-volunteer tasks).
  Future<List<ReliefRequest>> getCoordinationRequests({
    String? zoneFilter,
    String? priorityFilter,
  }) async {
    final query = {
      'status': 'verified',
    };

    final response = await _client.get(
      ApiConstants.requestsEndpoint,
      queryParams: query,
    );

    final List data = jsonDecode(response.body) as List;
    return data.map((e) => ReliefRequest.fromJson(e)).toList();
  }

  /// Current resource inventory for the logged-in NGO.
  Future<List<ResourceItem>> getResources() async {
    final response = await _client.get(ApiConstants.ngoResourcesEndpoint);
    final List data = jsonDecode(response.body) as List;
    return data.map((e) => ResourceItem.fromJson(e)).toList();
  }

  Future<void> updateResourceQuantity({
    required String resourceId,
    required int newQuantity,
  }) async {
    await _client.patch(
      '${ApiConstants.ngoResourcesEndpoint}/$resourceId',
      body: {'quantity': newQuantity},
    );
  }

  /// Creates an allocation linking a resource batch to a specific request,
  /// so duplicate effort across NGOs can be avoided (surfaced back through
  /// the admin duplicate-review flow).
  Future<Assignment> allocateResource({
    required String requestId,
    required String resourceId,
    required int quantity,
    String? notes,
  }) async {
    final response = await _client.post(
      ApiConstants.allocationsEndpoint,
      body: {
        'request_id': requestId,
        'resource_id': resourceId,
        'quantity': quantity,
        if (notes != null) 'notes': notes,
      },
    );
    return Assignment.fromJson(jsonDecode(response.body));
  }

  Future<List<Assignment>> getAllocationHistory({String? requestId}) async {
    final response = await _client.get(
      ApiConstants.allocationsEndpoint,
      queryParams: requestId != null ? {'request_id': requestId} : null,
    );
    final List data = jsonDecode(response.body) as List;
    return data.map((e) => Assignment.fromJson(e)).toList();
  }
}

/// Lightweight model for an NGO-managed resource, kept local to this
/// repository since it isn't part of the shared core models set.
class ResourceItem {
  final String id;
  final String name;
  final String unit;
  final int quantity;
  final String category; // food | water | medicine | shelter | transport

  ResourceItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
    required this.category,
  });

  factory ResourceItem.fromJson(Map<String, dynamic> json) => ResourceItem(
        id: json['id'] as String,
        name: json['name'] as String,
        unit: json['unit'] as String,
        quantity: json['quantity'] as int,
        category: json['category'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
        'quantity': quantity,
        'category': category,
      };
}
