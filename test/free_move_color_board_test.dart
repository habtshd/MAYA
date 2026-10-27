import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/free_move_color_board.dart';

void main() {
  testWidgets('FreeMoveColorBoard initializes with color and responds to taps and drags', (tester) async {
    Color? changedColor;
    String? changedHex;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 500,
              height: 400,
              child: FreeMoveColorBoard(
                initialColor: const Color(0xFF1B4332), // Secondary green
                onColorChanged: (c) => changedColor = c,
                onHexChanged: (h) => changedHex = h,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify HEX field has initial color
    expect(find.text('#1B4332'), findsOneWidget);

    // 1. Drag on the 2D canvas
    final canvasFinder = find.byKey(const Key('free_move_2d_canvas'));
    expect(canvasFinder, findsOneWidget);

    final gesture2d = await tester.startGesture(tester.getCenter(canvasFinder));
    await gesture2d.moveBy(const Offset(30, 20));
    await gesture2d.up();
    await tester.pumpAndSettle();

    expect(changedColor, isNotNull);
    expect(changedHex, isNotNull);

    // 2. Drag on the Hue slider
    final hueFinder = find.byKey(const Key('free_move_hue_slider'));
    expect(hueFinder, findsOneWidget);

    final gestureHue = await tester.startGesture(tester.getCenter(hueFinder));
    await gestureHue.moveBy(const Offset(50, 0));
    await gestureHue.up();
    await tester.pumpAndSettle();

    expect(changedColor, isNotNull);
    expect(changedHex, isNotNull);

    // 3. Tap on a swatch
    final bronzeFinder = find.byWidgetPredicate(
      (w) => w is InkWell && w.child is Container,
    ).first;
    await tester.tap(bronzeFinder);
    await tester.pumpAndSettle();

    expect(changedHex, isNotNull);
  });
}
