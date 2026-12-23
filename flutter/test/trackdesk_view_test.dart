import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/desktop/widgets/trackdesk_toolbar_items.dart';
import '../lib/models/trackdesk_fit.dart';

void main() {
  test('fit both axes on resize, portrait displays and fractional DPI', () {
    for (final screen in [const Size(3840, 2160), const Size(1080, 1920), const Size(7680, 2160)]) {
      for (final window in [const Size(1366, 710), const Size(512, 410), const Size(1024.8, 577.6), const Size(1920, 1080)]) {
        final scale = fitRemoteScreen(window.width, window.height,
            screen.width.toInt(), screen.height.toInt());
        expect(screen.width * scale, lessThanOrEqualTo(window.width + 0.0001));
        expect(screen.height * scale, lessThanOrEqualTo(window.height + 0.0001));
        expect((screen.width * scale - window.width).abs() < 0.0001 ||
            (screen.height * scale - window.height).abs() < 0.0001, isTrue);
      }
    }
  });

  testWidgets('all toolbar commands remain visible as the window narrows', (tester) async {
    for (final width in [600.0, 280.0, 172.0, 540.0]) {
      await tester.pumpWidget(MaterialApp(home: Material(child: Center(child: SizedBox(
        width: width,
        child: TrackDeskToolbarItems(axis: Axis.horizontal, items: List.generate(11,
          (i) => SizedBox(key: ValueKey(i), width: 36, height: 44))),
      )))));
      final bar = tester.getRect(find.byType(TrackDeskToolbarItems));
      for (int i = 0; i < 11; i++) {
        final box = tester.getRect(find.byKey(ValueKey(i)));
        expect(bar.contains(box.center), isTrue);
        expect(box.left, greaterThanOrEqualTo(bar.left));
        expect(box.right, lessThanOrEqualTo(bar.right));
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('mouse hover shows the description within 300 ms', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Material(child: Center(
      child: TrackDeskHints(child: Tooltip(message: 'Вписать в окно',
        child: Icon(Icons.desktop_windows))),
    ))));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.desktop_windows)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Вписать в окно'), findsOneWidget);
    await mouse.removePointer();
    await tester.pumpAndSettle();
  });
}
