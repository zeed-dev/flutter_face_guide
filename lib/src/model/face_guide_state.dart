import 'face_guide_status.dart';
import 'face_quality_report.dart';

/// Immutable snapshot of the guidance flow state.
class FaceGuideState {
  /// Creates a state snapshot.
  const FaceGuideState({
    required this.status,
    required this.instruction,
    this.quality,
  });

  /// Returns the initial state before guidance starts.
  factory FaceGuideState.idle() {
    return const FaceGuideState(
      status: FaceGuideStatus.idle,
      instruction: 'Initialize flow to start face guidance.',
    );
  }

  /// High-level flow status that drives UI behavior.
  final FaceGuideStatus status;

  /// Human-readable instruction for the current step.
  final String instruction;

  /// Most recent quality report, if available.
  final FaceQualityReport? quality;

  /// Clones this state with selective overrides.
  FaceGuideState copyWith({
    FaceGuideStatus? status,
    String? instruction,
    FaceQualityReport? quality,
  }) {
    return FaceGuideState(
      status: status ?? this.status,
      instruction: instruction ?? this.instruction,
      quality: quality ?? this.quality,
    );
  }
}
