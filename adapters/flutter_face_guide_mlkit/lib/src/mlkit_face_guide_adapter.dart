import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_face_guide/flutter_face_guide.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// ML Kit adapter that maps face detection output into guidance-friendly scores.
class MlKitFaceGuideAdapter {
  /// Creates an adapter with an optional custom detector.
  MlKitFaceGuideAdapter({FaceDetector? detector})
      : _detector = detector ??
            FaceDetector(
              options: FaceDetectorOptions(
                performanceMode: FaceDetectorMode.fast,
                enableContours: false,
                enableLandmarks: false,
                enableClassification: false,
              ),
            );

  final FaceDetector _detector;

  /// Analyzes an [image] and returns normalized face guidance metrics.
  ///
  /// [frameWidth] and [frameHeight] should describe the coordinate space used
  /// by the detector output bounding boxes.
  Future<MlKitFaceAnalysis> analyze({
    required InputImage image,
    required int frameWidth,
    required int frameHeight,
  }) async {
    final faces = await _detector.processImage(image);
    final primaryFace = faces.isEmpty ? null : faces.first;

    final centerRatio = _faceCenterRatio(
      primaryFace?.boundingBox,
      frameWidth: frameWidth,
      frameHeight: frameHeight,
    );

    return MlKitFaceAnalysis(
      faceCount: faces.length,
      faceCenterRatio: centerRatio,
      primaryFaceBox: primaryFace?.boundingBox,
    );
  }

  /// Releases native detector resources.
  Future<void> dispose() => _detector.close();

  double _faceCenterRatio(
    Rect? faceRect, {
    required int frameWidth,
    required int frameHeight,
  }) {
    if (faceRect == null || frameWidth <= 0 || frameHeight <= 0) {
      return 0;
    }

    final cx = faceRect.center.dx;
    final cy = faceRect.center.dy;
    final nx = ((cx / frameWidth) - 0.5).abs() * 2.0;
    final ny = ((cy / frameHeight) - 0.5).abs() * 2.0;

    final distance = math.sqrt(nx * nx + ny * ny);
    final maxDistance = math.sqrt(2.0);

    return (1.0 - (distance / maxDistance)).clamp(0.0, 1.0);
  }
}

/// Output from [MlKitFaceGuideAdapter.analyze].
class MlKitFaceAnalysis {
  /// Creates a face analysis snapshot.
  const MlKitFaceAnalysis({
    required this.faceCount,
    required this.faceCenterRatio,
    this.primaryFaceBox,
  });

  /// Number of faces detected in the current sample.
  final int faceCount;

  /// Normalized center score in `[0.0, 1.0]` for the primary face.
  final double faceCenterRatio;

  /// Bounding box for the primary face when available.
  final Rect? primaryFaceBox;

  /// Converts analysis into `QualityInput` expected by `flutter_face_guide`.
  ///
  /// Brightness and sharpness are intentionally injected by the host app,
  /// because their computation is pipeline-specific.
  QualityInput toQualityInput({
    required double brightness,
    required double sharpness,
  }) {
    return QualityInput(
      brightness: brightness,
      sharpness: sharpness,
      faceCenterRatio: faceCenterRatio,
    );
  }
}
