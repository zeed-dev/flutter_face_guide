/// Lifecycle states emitted by [FaceGuideController].
enum FaceGuideStatus {
  /// Guidance has not started yet.
  idle,

  /// User should adjust position and camera conditions.
  aligning,

  /// Quality checks passed and capture can proceed.
  ready,

  /// Optional hold-still challenge is running.
  challenging,

  /// Capture is in progress.
  capturing,

  /// Guidance is temporarily paused.
  paused,

  /// Capture completed successfully.
  success,

  /// Capture failed due to flow or quality conditions.
  failed,
}
