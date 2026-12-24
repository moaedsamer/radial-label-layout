import 'dart:io';
import 'dart:math';

import '../lib/geometry.dart';

/// Exercises geometry without a device, network, or test runner.
void main() {
  final random = Random(51);
  for (var i = 0; i < 1000; i++) {
    final count = random.nextInt(80);
    final labels = List.generate(
        count,
        (n) => RadialLabel(
            n, i % 10 == 0 ? 0 : (random.nextDouble() - 0.5) * 8 * pi,
            priority: random.nextInt(4)));
    final sizes = List.generate(
        count,
        (_) => (
              width: random.nextDouble() * 160,
              height: 6 + random.nextDouble() * 35
            ));
    final layout = layoutRadialLabels<int>(
      labels: labels,
      measure: (n) => sizes[n],
      width: 480,
      height: 240,
      radius: 90,
      padding: 7,
      gap: 4,
    );
    void check(bool ok) {
      if (!ok) throw StateError('Geometry invariant failed on case $i');
    }

    check(layout.placed.length + layout.hidden.length == count);
    for (final label in labels) {
      check(layout.placed.containsKey(label.id) !=
          layout.hidden.containsKey(label.id));
    }
    final previous = <bool, LabelPlacement>{};
    for (final item in layout.placed.values) {
      const eps = 1e-7;
      check(item.top >= 7 - eps && item.top + item.size.height <= 233 + eps);
      check(item.left >= 7 - eps && item.left + item.size.width <= 473 + eps);
      final right = item.left > 240;
      check(right ? item.left >= 330 : item.left + item.size.width <= 150);
      final prev = previous[right];
      if (prev != null) {
        check(prev.top + prev.size.height + 4 <= item.top + eps);
        check(prev.leader.first.y <= item.leader.first.y + eps);
      }
      previous[right] = item;
      final start = item.leader.first;
      check((pow(start.x - 240, 2) + pow(start.y - 120, 2) - 8100).abs() < eps);
      check((item.leader.last.y - item.top - item.size.height / 2).abs() < eps);
    }
  }
  stdout.writeln('1,000 deterministic geometry cases passed.');
}
