import 'face_quality_report.dart';

/// Result object returned by [FaceGuideController.capture].
class FaceCaptureResult {
  /// Creates a capture result.
  const FaceCaptureResult({
    required this.ok,
    required this.quality,
    this.imagePath,
    this.reason,
  });

  /// Whether capture passed all flow and quality checks.
  final bool ok;

  /// Optional image path when the integration stores a captured image.
  final String? imagePath;

  /// Quality report associated with this capture attempt.
  final FaceQualityReport quality;

  /// Machine-readable failure reason when [ok] is `false`.
  final String? reason;
}
