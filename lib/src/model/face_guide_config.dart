/// Runtime policy for face-capture guidance and quality gating.
///
/// All thresholds are expected to be normalized values in `[0.0, 1.0]`.
class FaceGuideConfig {
  /// Creates a guidance configuration.
  const FaceGuideConfig({
    this.enableChallenge = false,
    this.challengeHoldDuration = const Duration(seconds: 2),
    this.minBrightness = 0.35,
    this.minSharpness = 0.30,
    this.minFaceCenterRatio = 0.60,
  });

  /// Enables an extra hold-still step before capture succeeds.
  final bool enableChallenge;

  /// Duration for the optional challenge step.
  final Duration challengeHoldDuration;

  /// Minimum acceptable scene brightness.
  final double minBrightness;

  /// Minimum acceptable image sharpness.
  final double minSharpness;

  /// Minimum acceptable centered-face score.
  final double minFaceCenterRatio;
}
