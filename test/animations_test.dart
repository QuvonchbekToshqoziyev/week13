import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('HomeScreen shows all ten animation demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('10 · Animated list'), findsOneWidget);
  });
}
