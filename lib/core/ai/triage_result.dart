import '../enums/priority.dart';

/// Output of the on-device triage classifier for a single relief request.
///
/// This is a plain local model — it never touches the network. It is
/// produced by [TriageClassifier.classify] and consumed by the UI /
/// repositories to pre-fill or flag a request's [Priority] before it
/// reaches the backend's own (server-side) priority pipeline.
class TriageResult {
  /// Predicted priority bucket for this request.
  final Priority priority;

  /// Model confidence for [priority], in the range 0.0–1.0.
  final double confidence;

  /// Per-class scores as returned by the model, keyed by priority name
  /// (e.g. {"low": 0.05, "medium": 0.21, "high": 0.74}). Kept around so
  /// the UI can show "why" without re-running inference.
  final Map<String, double> classScores;

  /// Whether this result came from the on-device model (true) or from
  /// the [FeatureExtractor]'s rule-based fallback because the model
  /// wasn't loaded (false). Surfaced so we never silently pass off a
  /// fallback guess as a confident model prediction.
  final bool isModelPrediction;

  const TriageResult({
    required this.priority,
    required this.confidence,
    required this.classScores,
    required this.isModelPrediction,
  });

  factory TriageResult.fallback(Priority priority) {
    return TriageResult(
      priority: priority,
      confidence: 0.0,
      classScores: const {},
      isModelPrediction: false,
    );
  }

  @override
  String toString() =>
      'TriageResult(priority: ${priority.value}, confidence: '
      '${confidence.toStringAsFixed(2)}, onDevice: $isModelPrediction)';
}
