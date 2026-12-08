import 'package:flutter_test/flutter_test.dart';
import 'package:aliquid_example/main.dart';

void main() {
  testWidgets('LiquidGlassShowcaseApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const LiquidGlassShowcaseApp());
    await tester.pump();
    expect(find.text('Liquid Glass UI'), findsOneWidget);
  });
}
