# flutter_face_guide_mlkit

Optional ML Kit adapter for `flutter_face_guide`.

This package keeps `flutter_face_guide` engine-agnostic while providing a
convenient bridge from `google_mlkit_face_detection` output to
`QualityInput`.

## What This Adapter Does

- runs face detection using ML Kit
- computes a normalized face-center score
- exposes a helper to build `QualityInput`

## What This Adapter Does Not Do

- does not replace your brightness estimator
- does not replace your sharpness estimator
- does not perform biometric verification

## Usage

```dart
import 'package:flutter_face_guide/flutter_face_guide.dart';
import 'package:flutter_face_guide_mlkit/flutter_face_guide_mlkit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

final adapter = MlKitFaceGuideAdapter();

final report = await adapter.analyze(
  image: inputImage,
  frameWidth: frameWidth,
  frameHeight: frameHeight,
);

controller.updateQuality(
  report.toQualityInput(
    brightness: brightnessScore,
    sharpness: sharpnessScore,
  ),
);
```

## License

`google_mlkit_face_detection` is MIT-licensed. This adapter only depends on it
as a package dependency.
