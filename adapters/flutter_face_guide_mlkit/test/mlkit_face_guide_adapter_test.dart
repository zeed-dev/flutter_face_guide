import 'package:flutter_face_guide_mlkit/flutter_face_guide_mlkit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toQualityInput uses face center ratio from analysis', () {
    const analysis = MlKitFaceAnalysis(
      faceCount: 1,
      faceCenterRatio: 0.75,
      primaryFaceBox: null,
    );

    final input = analysis.toQualityInput(
      brightness: 0.5,
      sharpness: 0.4,
    );

    expect(input.brightness, 0.5);
    expect(input.sharpness, 0.4);
    expect(input.faceCenterRatio, 0.75);
  });
}
