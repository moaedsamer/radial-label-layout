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
}
