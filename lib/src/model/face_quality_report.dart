/// Output of quality evaluation for a single frame/sample.
class FaceQualityReport {
  /// Creates a quality report.
  const FaceQualityReport({
    required this.brightness,
    required this.sharpness,
    required this.faceCenterRatio,
    required this.passed,
    required this.issues,
  });

  /// Measured brightness score in `[0.0, 1.0]`.
  final double brightness;

  /// Measured sharpness score in `[0.0, 1.0]`.
  final double sharpness;

  /// Face centering score in `[0.0, 1.0]`.
  final double faceCenterRatio;

  /// Whether all configured thresholds were satisfied.
  final bool passed;

  /// Issue keys describing failed checks.
  final List<String> issues;
}
