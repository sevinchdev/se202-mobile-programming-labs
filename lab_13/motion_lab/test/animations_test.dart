import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('box grows during the animation and ends at 220', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump(); // starts the animation
    await tester.pump(const Duration(milliseconds: 300));
    final mid = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(mid, greaterThan(100));
    expect(mid, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
  });

  testWidgets('AnimatedOpacity reaches 1.0', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final fade = tester.widget<FadeTransition>(find.descendant(
      of: find.byType(AnimatedOpacity),
      matching: find.byType(FadeTransition),
    ));
    expect(fade.opacity.value, 1.0);
  });

    testWidgets('explicit demo shows 50 % after one second', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));
    await tester.tap(find.text('Forward'));
    await tester.pump(); // first frame, the ticker starts
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('staggered box ends 200 wide', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
  });

    testWidgets('animated list adds and removes an item', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.pumpAndSettle(); // let the insert finish before tapping
    await tester.tap(find.descendant(
      of: find.widgetWithText(Card, 'Item 4'),
      matching: find.byIcon(Icons.delete),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('hero demo opens the detail page', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));
    await tester.tap(find.text('Red')); // the first box
    await tester.pumpAndSettle();
    expect(find.text('box-0'), findsOneWidget); // detail app bar title
  });

    test('RingPainter repaints only when progress changes', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo animates and contains a WavePainter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is WavePainter,
      ),
      findsOneWidget,
    );
  });
}