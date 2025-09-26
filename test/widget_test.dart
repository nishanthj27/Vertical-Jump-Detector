import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_jump_detector/main.dart';

void main() {
  testWidgets('App launches test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const VerticalJumpApp());

    // Verify that the app title is shown
    expect(find.text('Fitness Tests'), findsOneWidget);
    expect(find.text('Vertical Jump'), findsOneWidget);
  });
}
