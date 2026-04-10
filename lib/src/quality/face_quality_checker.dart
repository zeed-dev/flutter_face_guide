import '../model/face_guide_config.dart';
import '../model/face_quality_report.dart';
import 'quality_input.dart';

/// Stateless evaluator that maps [QualityInput] into pass/fail issues.
class FaceQualityChecker {
  /// Creates a quality checker bound to a configuration policy.
  const FaceQualityChecker({required this.config});

  /// Threshold policy used during evaluation.
  final FaceGuideConfig config;

  /// Evaluates [input] against configured thresholds.
  ///
  /// The report includes issue keys to support deterministic UI messaging and
  /// analytics.
  FaceQualityReport evaluate(QualityInput input) {
    final issues = <String>[];

    if (input.brightness < config.minBrightness) {
      issues.add('low_brightness');
    }
    if (input.sharpness < config.minSharpness) {
      issues.add('low_sharpness');
    }
    if (input.faceCenterRatio < config.minFaceCenterRatio) {
      issues.add('face_out_of_frame');
    }

    return FaceQualityReport(
      brightness: input.brightness,
      sharpness: input.sharpness,
      faceCenterRatio: input.faceCenterRatio,
      passed: issues.isEmpty,
      issues: issues,
    );
  }
}
