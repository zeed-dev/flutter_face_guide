/// Normalized quality metrics provided by the host application.
class QualityInput {
  /// Creates an input payload for quality evaluation.
  const QualityInput({
    required this.brightness,
    required this.sharpness,
    required this.faceCenterRatio,
  });

  /// Brightness score in `[0.0, 1.0]`.
  final double brightness;

  /// Sharpness score in `[0.0, 1.0]`.
  final double sharpness;

  /// Centering score in `[0.0, 1.0]`.
  final double faceCenterRatio;
}
