import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_face_guide/flutter_face_guide.dart';

void main() {
  test('quality checker passes when values are above thresholds', () {
    const config = FaceGuideConfig(
      minBrightness: 0.4,
      minSharpness: 0.5,
      minFaceCenterRatio: 0.6,
    );
    const checker = FaceQualityChecker(config: config);

    const input = QualityInput(
      brightness: 0.8,
      sharpness: 0.9,
      faceCenterRatio: 0.85,
    );

    final report = checker.evaluate(input);
    expect(report.passed, isTrue);
    expect(report.issues, isEmpty);
  });

  test('quality checker reports failed conditions', () {
    const config = FaceGuideConfig(
      minBrightness: 0.7,
      minSharpness: 0.7,
      minFaceCenterRatio: 0.7,
    );
    const checker = FaceQualityChecker(config: config);

    const input = QualityInput(
      brightness: 0.1,
      sharpness: 0.2,
      faceCenterRatio: 0.3,
    );

    final report = checker.evaluate(input);
    expect(report.passed, isFalse);
    expect(report.issues, contains('low_brightness'));
    expect(report.issues, contains('low_sharpness'));
    expect(report.issues, contains('face_out_of_frame'));
  });

  test('controller transitions to ready and capture success', () async {
    final controller = FaceGuideController();

    await controller.start();
    controller.updateQuality(
      const QualityInput(
        brightness: 0.9,
        sharpness: 0.9,
        faceCenterRatio: 0.9,
      ),
    );
    final result = await controller.capture();

    expect(controller.currentState.status, FaceGuideStatus.success);
    expect(result.ok, isTrue);

    await controller.dispose();
  });

  test('controller capture fails when quality is poor', () async {
    final controller = FaceGuideController();

    await controller.start();
    controller.updateQuality(
      const QualityInput(
        brightness: 0.1,
        sharpness: 0.1,
        faceCenterRatio: 0.1,
      ),
    );
    final result = await controller.capture();

    expect(result.ok, isFalse);
    expect(result.reason, 'quality_check_failed');
    expect(controller.currentState.status, FaceGuideStatus.failed);

    await controller.dispose();
  });
}
