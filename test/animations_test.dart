import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('HomeScreen shows all ten animation demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('10 · Animated list'), findsOneWidget);
  });

  // T7.1: ImplicitDemo box width animates between 100 and 220
  testWidgets('ImplicitDemo animates container width on FAB tap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    expect(tester.getSize(find.byType(AnimatedContainer)).width, 100);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
  });

  // T7.2: AnimatedOpacity internal FadeTransition reaches 1.0 after tap
  testWidgets('ImplicitDemo AnimatedOpacity reaches 1.0 after tap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  // T11.1: ExplicitDemo reaches 50 % after 1s of Forward
  testWidgets('ExplicitDemo shows 50 % at 1s after tapping Forward', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  // T11.2: StaggeredDemo Container settles at width 200 after FAB tap
  testWidgets('StaggeredDemo container settles to width 200', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(Container)).width, 200);
  });
}
