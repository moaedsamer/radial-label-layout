import 'package:flutter_test/flutter_test.dart';
import 'package:radial_label_layout/geometry.dart';
import '../tool/verify.dart' as invariants;

void main() {
  RadialLayout<String> solve(List<RadialLabel<String>> labels,
          {double h = 120, double r = 20}) =>
      layoutRadialLabels(
          labels: labels,
          measure: (id) => (width: id == 'long' ? 150.0 : 24.0, height: 18.0),
          width: 200,
          height: h,
          radius: r);
  test('symmetric collisions move both labels equally', () {
    final result = solve(const [RadialLabel('a', 0), RadialLabel('b', 0)]);
    expect(result.placed['a']!.top, 40);
    expect(result.placed['b']!.top, 62);
    expect(result.placed['a']!.leader.last, (x: 138.0, y: 49.0));
    expect(result.placed.clear, throwsUnsupportedError);
  });
  test('both sides are independent, with priority then input order', () {
    final result = solve(const [
      RadialLabel('a', 0),
      RadialLabel('b', 0),
      RadialLabel('c', 0, priority: 2),
      RadialLabel.degrees('d', 180),
      RadialLabel('long', 0, priority: 99)
    ], h: 40);
    expect(result.placed.keys, unorderedEquals(['a', 'c', 'd']));
    expect(result.hidden,
        {'b': HiddenReason.noVerticalSpace, 'long': HiddenReason.tooWide});
  });
  test('coincident vertical labels use the same side on subsequent turns', () {
    final result = solve(const [
      RadialLabel.degrees('a', -90),
      RadialLabel.degrees('b', 270),
      RadialLabel.degrees('c', 90)
    ]);
    expect(result.placed['a']!.left, greaterThan(100));
    expect(result.placed['b']!.left, greaterThan(100));
    expect(result.placed['c']!.left, lessThan(100));
    expect(
        result.placed['a']!.top + 22, closeTo(result.placed['b']!.top, 1e-6));
  });
  test('duplicate IDs, invalid angles, and impossible bounds fail early', () {
    expect(() => solve(const [RadialLabel('x', 1), RadialLabel('x', 2)]),
        throwsArgumentError);
    expect(
        () => solve(const [RadialLabel('x', double.nan)]), throwsArgumentError);
    expect(() => solve([], r: 70), throwsArgumentError);
    expect(solve([]).placed, isEmpty);
  });
  test('unequal heights keep the smallest required gap and share the shift',
      () {
    final result = layoutRadialLabels<int>(
      labels: const [RadialLabel(1, 0), RadialLabel(2, 0)],
      width: 240,
      height: 100,
      radius: 24,
      padding: 7,
      gap: 4,
      measure: (id) => (width: 32.0, height: id == 1 ? 10.0 : 30.0),
    );
    // Centers start at 50. The required distance is 5 + 4 + 15.
    expect(result.placed[1]!.top, 33);
    expect(result.placed[2]!.top, 47);
    expect(result.placed[1]!.leader.last.y, 38);
    expect(result.placed[2]!.leader.last.y, 62);
  });
  test('an exact fit includes padding and all connector space', () {
    final result = layoutRadialLabels<int>(
      labels: const [RadialLabel(1, 0), RadialLabel(2, 0), RadialLabel(3, 0)],
      width: 200,
      height: 64,
      radius: 20,
      padding: 10,
      gap: 4,
      measure: (id) => (width: id == 3 ? 48.1 : 48.0, height: 20.0),
    );
    expect(result.placed[1]!.top, 10);
    expect(result.placed[2]!.top, 34);
    expect(result.hidden[3], HiddenReason.tooWide);
  });
  test('seeded layout invariants', invariants.main);
}
