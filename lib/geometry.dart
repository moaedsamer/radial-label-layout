/// Geometry for circular callouts. This entry point imports only dart:math.
library;

import 'dart:math' as math;

/// A stable identity and an angle. Zero points right, increasing clockwise.
final class RadialLabel<T extends Object> {
  /// Uses radians. Higher priorities are considered first when space is tight.
  const RadialLabel(this.id, this.radians, {this.priority = 0});

  /// Uses clockwise degrees, starting at three o'clock.
  const RadialLabel.degrees(this.id, double degrees, {this.priority = 0})
      : radians = degrees * (math.pi / 180);

  /// Unique in a single layout. Must have stable equality and hashCode.
  final T id;

  /// Angle in radians, including negative angles and full turns.
  final double radians;

  /// Higher numbers win. Input order breaks ties.
  final int priority;
}

/// A width and height in the same units as the layout.
typedef LabelSize = ({double width, double height});

/// A point relative to the top-left corner of the canvas.
typedef LabelPoint = ({double x, double y});

/// Why a label was omitted.
enum HiddenReason {
  /// No room horizontally between the leader line and the canvas edge.
  tooWide,

  /// No vertical room left on this side after placing higher-priority labels.
  noVerticalSpace,
}

/// One positioned label. The original ID is the key in [RadialLayout.placed].
final class LabelPlacement {
  const LabelPlacement._(this.left, this.top, this.size, this.leader);

  /// Left edge of the text box.
  final double left;

  /// Top edge of the text box.
  final double top;

  /// Measured size passed by the caller.
  final LabelSize size;

  /// A polyline from the circle to the label, in drawing order.
  final List<LabelPoint> leader;
}

/// Every input ID appears exactly once in either [placed] or [hidden].
final class RadialLayout<T extends Object> {
  RadialLayout._(Map<T, LabelPlacement> visible, Map<T, HiddenReason> omitted)
      : placed = Map.unmodifiable(visible),
        hidden = Map.unmodifiable(omitted);

  /// Positions of the labels that fit, keyed by ID.
  final Map<T, LabelPlacement> placed;

  /// Omitted labels and reasons, useful for building a legend.
  final Map<T, HiddenReason> hidden;
}

typedef _Anchor<T extends Object> = ({
  T id,
  int priority,
  int index,
  LabelSize size,
  double x,
  double y
});

void _check(double value, String name, {bool positive = false}) {
  if (!value.isFinite || (positive ? value <= 0 : value < 0)) {
    throw ArgumentError.value(
        value,
        name,
        positive
            ? 'Expected a finite positive value'
            : 'Expected a finite non-negative value');
  }
}

/// Places labels outside a centered circle in two columns.
///
/// [measure] is called once per label. [radius] must fit within [width] and
/// [height] after [padding]. [leaderLength] is the horizontal distance from
/// the circle's outermost edge to the end of each connector. [labelGap] is
/// the horizontal space from that end to the text. [gap] separates text rows.
///
/// Placement is deterministic for the same ordered input. Higher priority wins
/// first, then earlier input. Omission is greedy, not maximum-cardinality.
/// Accepted labels keep their vertical anchor order on each side. They move
/// the least total squared vertical distance subject to spacing and bounds.
///
/// Throws [ArgumentError] on duplicate IDs, non-finite angles, invalid sizes
/// or an invalid circle. Runs in O(n log n) time and O(n) space.
RadialLayout<T> layoutRadialLabels<T extends Object>({
  required Iterable<RadialLabel<T>> labels,
  required LabelSize Function(T id) measure,
  required double width,
  required double height,
  required double radius,
  double padding = 0,
  double gap = 4,
  double leaderLength = 18,
  double labelGap = 4,
}) {
  _check(width, 'width', positive: true);
  _check(height, 'height', positive: true);
  _check(radius, 'radius', positive: true);
  _check(padding, 'padding');
  _check(gap, 'gap');
  _check(leaderLength, 'leaderLength');
  _check(labelGap, 'labelGap');
  final cx = width / 2;
  final cy = height / 2;
  if (radius + padding > math.min(cx, cy)) {
    throw ArgumentError.value(
        radius, 'radius', 'Circle exceeds the padded canvas');
  }
  final seen = <T>{};
  final left = <_Anchor<T>>[];
  final right = <_Anchor<T>>[];
  final visible = <T, LabelPlacement>{};
  final hidden = <T, HiddenReason>{};
  final maxWidth = cx - radius - padding - leaderLength - labelGap;
  final maxHeight = height - 2 * padding;
  for (final label in labels) {
    if (!seen.add(label.id)) {
      throw ArgumentError.value(label.id, 'id', 'Each label needs a unique ID');
    }
    if (!label.radians.isFinite) {
      throw ArgumentError.value(
          label.radians, 'radians', 'Expected a finite angle');
    }
    final size = measure(label.id);
    _check(size.width, 'measured width');
    _check(size.height, 'measured height', positive: true);
    if (size.width > maxWidth) {
      hidden[label.id] = HiddenReason.tooWide;
      continue;
    }
    final dx = math.cos(label.radians);
    final dy = math.sin(label.radians);
    // Snap vertical anchors consistently across whole turns: top right,
    // bottom left. This also removes tiny cos(pi/2) rounding errors.
    final onRight = dx.abs() < 1e-12 ? dy < 0 : dx > 0;
    (onRight ? right : left).add((
      id: label.id,
      index: seen.length - 1,
      priority: label.priority,
      size: size,
      x: cx + radius * dx,
      y: cy + radius * dy,
    ));
  }

  void arrange(List<_Anchor<T>> side, int direction) {
    side.sort((a, b) {
      final byPriority = b.priority.compareTo(a.priority);
      return byPriority != 0 ? byPriority : a.index.compareTo(b.index);
    });
    final kept = <_Anchor<T>>[];
    var used = 0.0;
    for (final item in side) {
      final next = used + (kept.isEmpty ? 0 : gap) + item.size.height;
      if (next > maxHeight) {
        hidden[item.id] = HiddenReason.noVerticalSpace;
      } else {
        kept.add(item);
        used = next;
      }
    }
    kept.sort((a, b) {
      final byY = a.y.compareTo(b.y);
      return byY != 0 ? byY : a.index.compareTo(b.index);
    });

    // Subtract a tightly packed stack. The leftover shifts must be
    // nondecreasing. Pool adjacent blocks whose means violate that order.
    final blocks = <({double sum, int count})>[];
    var cursor = padding;
    for (final item in kept) {
      var sum = item.y - (cursor + item.size.height / 2);
      var count = 1;
      while (blocks.isNotEmpty &&
          blocks.last.sum / blocks.last.count > sum / count) {
        final prev = blocks.removeLast();
        sum += prev.sum;
        count += prev.count;
      }
      blocks.add((sum: sum, count: count));
      cursor += item.size.height + gap;
    }
    final tangent = cx + direction * radius;
    final end = tangent + direction * leaderLength;
    final outer = end + direction * labelGap;
    var index = 0;
    cursor = padding;
    for (final block in blocks) {
      final shift = (block.sum / block.count).clamp(0.0, maxHeight - used);
      for (var i = 0; i < block.count; i++) {
        final item = kept[index++];
        final top = cursor + shift;
        final middle = top + item.size.height / 2;
        visible[item.id] = LabelPlacement._(
          direction > 0 ? outer : outer - item.size.width,
          top,
          item.size,
          List<LabelPoint>.unmodifiable([
            (x: item.x, y: item.y),
            (x: tangent, y: item.y),
            (x: end, y: middle),
          ]),
        );
        cursor += item.size.height + gap;
      }
    }
  }

  arrange(left, -1);
  arrange(right, 1);
  return RadialLayout._(visible, hidden);
}
