import 'dart:async';

import '../model/face_capture_result.dart';
import '../model/face_guide_config.dart';
import '../model/face_guide_state.dart';
import '../model/face_guide_status.dart';
import '../model/face_quality_report.dart';
import '../quality/face_quality_checker.dart';
import '../quality/quality_input.dart';

/// Orchestrates guidance state transitions and quality-gated capture.
class FaceGuideController {
  /// Creates a controller with an optional custom [FaceGuideConfig].
  FaceGuideController({FaceGuideConfig config = const FaceGuideConfig()})
      : _config = config,
        _qualityChecker = FaceQualityChecker(config: config),
        _state = FaceGuideState.idle();

  final FaceGuideConfig _config;
  final FaceQualityChecker _qualityChecker;
  final _stateController = StreamController<FaceGuideState>.broadcast();

  FaceGuideState _state;

  /// Broadcast stream of state changes for UI and logging consumers.
  Stream<FaceGuideState> get state => _stateController.stream;

  /// Current in-memory state snapshot.
  FaceGuideState get currentState => _state;

  /// Starts the guidance flow in aligning mode.
  Future<void> start() async {
    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.aligning,
        instruction: 'Center your face inside the frame.',
      ),
    );
  }

  /// Pauses the flow if guidance has started.
  Future<void> pause() async {
    if (_state.status == FaceGuideStatus.idle) {
      return;
    }
    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.paused,
        instruction: 'Guidance paused.',
      ),
    );
  }

  /// Resumes the flow after a pause.
  Future<void> resume() async {
    if (_state.status != FaceGuideStatus.paused) {
      return;
    }
    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.aligning,
        instruction: 'Center your face inside the frame.',
      ),
    );
  }

  /// Stops the flow and resets state to idle.
  Future<void> stop() async {
    _emitState(FaceGuideState.idle());
  }

  /// Updates quality and emits either `ready` or `aligning` state.
  void updateQuality(QualityInput input) {
    final report = _qualityChecker.evaluate(input);
    if (report.passed) {
      _emitState(
        _state.copyWith(
          status: FaceGuideStatus.ready,
          instruction: 'Perfect. You can capture now.',
          quality: report,
        ),
      );
      return;
    }

    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.aligning,
        instruction: _instructionFromIssues(report),
        quality: report,
      ),
    );
  }

  /// Attempts capture using either [input] or the last known quality report.
  ///
  /// Returns `ok=false` when the flow is not in a capturable state or quality
  /// checks fail.
  Future<FaceCaptureResult> capture({QualityInput? input}) async {
    if (_state.status == FaceGuideStatus.idle ||
        _state.status == FaceGuideStatus.paused) {
      return _failedCapture('flow_not_ready', _state.quality);
    }

    final report =
        input != null ? _qualityChecker.evaluate(input) : _state.quality;
    if (report == null || !report.passed) {
      return _failedCapture('quality_check_failed', report);
    }

    if (_config.enableChallenge) {
      _emitState(
        _state.copyWith(
          status: FaceGuideStatus.challenging,
          instruction: 'Hold still for challenge check.',
          quality: report,
        ),
      );
      await Future<void>.delayed(_config.challengeHoldDuration);
    }

    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.capturing,
        instruction: 'Capturing...',
        quality: report,
      ),
    );

    final result = FaceCaptureResult(
      ok: true,
      imagePath: null,
      quality: report,
      reason: null,
    );

    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.success,
        instruction: 'Capture success.',
        quality: report,
      ),
    );

    return result;
  }

  /// Releases stream resources.
  Future<void> dispose() async {
    await _stateController.close();
  }

  FaceCaptureResult _failedCapture(String reason, FaceQualityReport? report) {
    final fallbackReport = report ??
        const FaceQualityReport(
            brightness: 0,
            sharpness: 0,
            faceCenterRatio: 0,
            passed: false,
            issues: <String>['no_quality_data']);

    _emitState(
      _state.copyWith(
        status: FaceGuideStatus.failed,
        instruction: 'Capture failed: $reason',
        quality: fallbackReport,
      ),
    );

    return FaceCaptureResult(
      ok: false,
      quality: fallbackReport,
      reason: reason,
    );
  }

  String _instructionFromIssues(FaceQualityReport report) {
    // Priority order keeps instructions deterministic when multiple issues fail.
    if (report.issues.contains('low_brightness')) {
      return 'Lighting is too low. Move to a brighter area.';
    }
    if (report.issues.contains('low_sharpness')) {
      return 'Image is blurry. Hold the phone steady.';
    }
    if (report.issues.contains('face_out_of_frame')) {
      return 'Move your face to the center of the frame.';
    }
    return 'Adjust your position and try again.';
  }

  void _emitState(FaceGuideState next) {
    // Update local state first so synchronous readers see the latest value.
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(_state);
    }
  }
}
