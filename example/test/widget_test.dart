import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_face_guide_example/main.dart';

void main() {
  testWidgets('example app renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const FaceGuideExampleApp());

    expect(find.text('Face Guide Example'), findsOneWidget);
  });
}
