import '../../models/relief_request.dart';
import '../enums/priority.dart';

/// Converts a [ReliefRequest] into the fixed-length numeric feature
/// vector expected by `assets/models/triage_model.tflite`.
///
/// Feature order MUST match the order used when the model was trained
/// (see backend/app/ai/train.py + dataset/sample_requests.csv on the
/// backend side) — if that order ever changes, this list has to change
/// with it.
///
/// Index | Feature                                   | Range
/// ------|--------------------------------------------|------------
///   0   | category weight (known high-risk category)  | 0.0–1.0
///   1   | has photo attached                           | 0.0 / 1.0
///   2   | has GPS location attached                    | 0.0 / 1.0
///   3   | description length, normalized               | 0.0–1.0
///   4   | urgency keyword score (from description)      | 0.0–1.0
///   5   | minutes since created, normalized (capped)    | 0.0–1.0
class FeatureExtractor {
  const FeatureExtractor();

  static const int featureCount = 6;

  /// Categories treated as inherently higher risk when nothing else is
  /// known about the request yet (e.g. offline, no reviewer seen it).
  static const Map<String, double> _categoryWeights = {
    'medical': 1.0,
    'trapped': 1.0,
    'fire': 0.95,
    'rescue': 0.9,
    'water': 0.5,
    'food': 0.4,
    'shelter': 0.45,
    'electricity': 0.3,
    'other': 0.2,
  };

  static const List<String> _urgentKeywords = [
    'trapped',
    'unconscious',
    'bleeding',
    'not breathing',
    'collapsed',
    'child',
    'infant',
    'pregnant',
    'elderly',
    'drowning',
    'fire',
    'urgent',
    'emergency',
    'help immediately',
  ];

  List<double> extract(ReliefRequest request) {
    return List<double>.unmodifiable([
      _categoryScore(request.category),
      request.photoUrl != null && request.photoUrl!.isNotEmpty ? 1.0 : 0.0,
      request.latitude != null && request.longitude != null ? 1.0 : 0.0,
      _normalizedDescriptionLength(request.description),
      _keywordScore(request.description),
      _normalizedAge(request.createdAt),
    ]);
  }

  double _categoryScore(String category) {
    return _categoryWeights[category.toLowerCase()] ??
        _categoryWeights['other']!;
  }

  double _normalizedDescriptionLength(String? description) {
    if (description == null || description.isEmpty) return 0.0;
    // 300 characters treated as "fully descriptive" for normalization.
    return (description.length / 300.0).clamp(0.0, 1.0);
  }

  double _keywordScore(String? description) {
    if (description == null || description.isEmpty) return 0.0;
    final lower = description.toLowerCase();
    final hits = _urgentKeywords.where(lower.contains).length;
    if (_urgentKeywords.isEmpty) return 0.0;
    return (hits / _urgentKeywords.length).clamp(0.0, 1.0);
  }

  double _normalizedAge(DateTime createdAt) {
    final minutesElapsed = DateTime.now().difference(createdAt).inMinutes;
    // Requests older than 6 hours (360 min) are capped at 1.0 —
    // the longer something has waited, the higher its urgency weight.
    return (minutesElapsed / 360.0).clamp(0.0, 1.0);
  }

  /// Rule-based priority guess used when the tflite model isn't
  /// available (e.g. failed to load). Kept in the same file as the
  /// extractor since it shares the same feature reasoning.
  Priority fallbackPriority(ReliefRequest request) {
    final features = extract(request);
    final score =
        (features[0] * 0.4) + (features[4] * 0.4) + (features[5] * 0.2);

    if (score >= 0.6) return Priority.high;
    if (score >= 0.3) return Priority.medium;
    return Priority.low;
  }
}
