import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:radial_label_layout/radial_label_layout.dart';

void main() {
  testWidgets(
      'uses the ambient text scale, preserves the center and exposes overflow',
      (tester) async {
    late RadialLayout<int> latest;
    Widget build(double scale) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Center(
                child: SizedBox(
                    width: 300,
                    height: 64,
                    child: RadialLabels<int>(
                      radius: 25,
                      style: const TextStyle(fontSize: 12, height: 1),
                      labels: const [
                        RadialLabel(1, 0),
                        RadialLabel(2, 0),
                        RadialLabel(3, 0, priority: 2)
                      ],
                      labelText: (n) => 'L$n',
                      overlayBuilder: (context, result) {
                        latest = result;
                        return const SizedBox.shrink();
                      },
                      child: const ColoredBox(color: Color(0xff121212)),
                    )))));
    await tester.pumpWidget(build(1));
    expect(latest.placed, hasLength(3));
    expect(find.text('L3', findRichText: true), findsOneWidget);
    expect(tester.getSize(find.byType(ColoredBox)), const Size.square(50));
    await tester.pumpWidget(build(2));
    expect(latest.placed, hasLength(2));
    expect(latest.hidden[2], HiddenReason.noVerticalSpace);
    expect(find.text('L3', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps repeated display names separate by ID and side in RTL',
      (tester) async {
    late RadialLayout<String> latest;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.noScaling),
          child: Center(
            child: SizedBox(
              width: 400,
              height: 120,
              child: RadialLabels<String>(
                radius: 25,
                style: const TextStyle(fontSize: 12, height: 1),
                labels: const [
                  RadialLabel.degrees('east', 0),
                  RadialLabel.degrees('west', 180),
                ],
                labelText: (_) => 'Hub',
                overlayBuilder: (context, result) {
                  latest = result;
                  return const SizedBox.shrink();
                },
                child: const ColoredBox(color: Color(0xff121212)),
              ),
            ),
          ),
        ),
      ),
    );

    expect(latest.placed.keys, unorderedEquals(['east', 'west']));
    expect(latest.hidden, isEmpty);

    final circle = tester.getRect(find.byType(ColoredBox));
    final eastRect = tester.getRect(find.byKey(const ValueKey<String>('east')));
    final westRect = tester.getRect(find.byKey(const ValueKey<String>('west')));

    expect(eastRect.left, greaterThanOrEqualTo(circle.right));
    expect(westRect.right, lessThanOrEqualTo(circle.left));
    expect(latest.placed['east']!.left, greaterThanOrEqualTo(225));
    expect(
      latest.placed['west']!.left + latest.placed['west']!.size.width,
      lessThanOrEqualTo(175),
    );

    final eastRichText = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('east')),
        matching: find.byType(RichText),
      ),
    );
    final westRichText = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('west')),
        matching: find.byType(RichText),
      ),
    );
    expect(eastRichText.textDirection, TextDirection.rtl);
    expect(westRichText.textDirection, TextDirection.rtl);
    expect(eastRichText.text.toPlainText(), 'Hub');
    expect(westRichText.text.toPlainText(), 'Hub');
    expect(find.text('Hub', findRichText: true), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
