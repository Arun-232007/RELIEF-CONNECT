import 'package:tflite_flutter/tflite_flutter.dart';

import '../../models/relief_request.dart';
import '../enums/priority.dart';
import 'feature_extractor.dart';
import 'triage_result.dart';

/// Runs the on-device triage model against a [ReliefRequest] so a
/// priority suggestion is available immediately, even with zero
/// connectivity. This is a *local* pre-triage signal only — the
/// backend's own priority_service.py has the final say once the
/// device is back online and the request syncs.
///
/// Usage:
/// ```dart
/// final classifier = TriageClassifier();
/// await classifier.load();
/// final result = classifier.classify(request);
/// classifier.dispose();
/// ```
class TriageClassifier {
  TriageClassifier({FeatureExtractor? featureExtractor})
      : _featureExtractor = featureExtractor ?? const FeatureExtractor();

  static const String _modelAssetPath = 'assets/models/triage_model.tflite';

  final FeatureExtractor _featureExtractor;

  Interpreter? _interpreter;
  bool get isLoaded => _interpreter != null;

  static const List<Priority> _classOrder = [
    Priority.low,
    Priority.medium,
    Priority.high,
  ];

  /// Loads the bundled tflite model. Safe to call more than once;
  /// subsequent calls are no-ops while a model is already loaded.
  Future<void> load() async {
    if (_interpreter != null) return;

    try {
      _interpreter = await Interpreter.fromAsset(_modelAssetPath);
    } catch (e) {
      // Model missing/corrupt shouldn't crash triage — callers fall
      // back to FeatureExtractor.fallbackPriority instead.
      _interpreter = null;
    }
  }

  /// Classifies a single request. Falls back to a rule-based guess
  /// (see [FeatureExtractor.fallbackPriority]) if the model hasn't
  /// been loaded or inference fails for any reason.
  TriageResult classify(ReliefRequest request) {
    final interpreter = _interpreter;

    if (interpreter == null) {
      return TriageResult.fallback(
        _featureExtractor.fallbackPriority(request),
      );
    }

    try {
      final features = _featureExtractor.extract(request);
      final input = [features];
      final output = [List<double>.filled(_classOrder.length, 0.0)];

      interpreter.run(input, output);

      final scores = output[0];
      var bestIndex = 0;
      for (var i = 1; i < scores.length; i++) {
        if (scores[i] > scores[bestIndex]) bestIndex = i;
      }

      final classScores = <String, double>{
        for (var i = 0; i < _classOrder.length; i++)
          _classOrder[i].value: scores[i],
      };

      return TriageResult(
        priority: _classOrder[bestIndex],
        confidence: scores[bestIndex],
        classScores: classScores,
        isModelPrediction: true,
      );
    } catch (e) {
      return TriageResult.fallback(
        _featureExtractor.fallbackPriority(request),
      );
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
