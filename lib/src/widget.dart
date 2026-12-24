import 'package:flutter/widgets.dart';

import '../geometry.dart';

/// A centered dial with measured, single-line labels and connector lines.
///
/// Supply a bounded width and height, for example with a [SizedBox]. The
/// optional [child] occupies a centered square with side 2 × [radius].
/// Use [layoutRadialLabels] directly for arbitrary widgets or a custom legend.
class RadialLabels<T extends Object> extends StatelessWidget {
  /// Creates a dial. Labels must have unique IDs.
  const RadialLabels({
    super.key,
    required this.labels,
    required this.radius,
    this.child,
    this.labelText,
    this.style,
    this.lineColor = const Color(0xff8296a6),
    this.gap = 4,
    this.padding = 0,
    this.leaderLength = 18,
    this.labelGap = 4,
    this.overlayBuilder,
  });

  /// Ordered labels. Earlier entries win ties in priority.
  final List<RadialLabel<T>> labels;

  /// Radius of the centered dial in logical pixels.
  final double radius;

  /// An optional chart, image or other widget in the middle of the dial.
  final Widget? child;

  /// Formats each ID once per layout. Defaults to the ID's string form.
  final String Function(T id)? labelText;

  /// Text style merged with the surrounding [DefaultTextStyle].
  final TextStyle? style;

  /// Stroke color of the one-pixel connector lines.
  final Color lineColor;

  /// Minimum space between label rows.
  final double gap;

  /// Inset from each outer edge of the canvas.
  final double padding;

  /// Horizontal width available to fan out the connectors.
  final double leaderLength;

  /// Space between each line and its label.
  final double labelGap;

  /// Builds a full-size overlay, for example a count of labels that did not fit.
  /// This runs during layout. Do not mutate state from this callback.
  final Widget Function(BuildContext context, RadialLayout<T> result)?
      overlayBuilder;

  @override
  Widget build(BuildContext context) {
    final defaults = DefaultTextStyle.of(context);
    var effectiveStyle = defaults.style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      effectiveStyle =
          effectiveStyle.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    return LayoutBuilder(builder: (context, box) {
      if (!box.hasBoundedWidth || !box.hasBoundedHeight) {
        throw FlutterError('RadialLabels needs a bounded width and height. '
            'Wrap it in a SizedBox or Expanded.');
      }
      final spans = <T, TextSpan>{};
      final layout = layoutRadialLabels<T>(
        labels: labels,
        radius: radius,
        width: box.maxWidth,
        height: box.maxHeight,
        padding: padding,
        gap: gap,
        labelGap: labelGap,
        leaderLength: leaderLength,
        measure: (id) {
          final span = TextSpan(
              text: labelText?.call(id) ?? id.toString(),
              style: effectiveStyle);
          spans[id] = span;
          final painter = TextPainter(
            text: span,
            textDirection: direction,
            textScaler: scaler,
            locale: locale,
            maxLines: 1,
            textHeightBehavior: defaults.textHeightBehavior,
          );
          try {
            painter.layout();
            return (
              width: painter.width.ceilToDouble(),
              height: painter.height.ceilToDouble()
            );
          } finally {
            painter.dispose();
          }
        },
      );
      return Stack(fit: StackFit.expand, children: [
        if (child != null)
          Center(child: SizedBox.square(dimension: 2 * radius, child: child)),
        IgnorePointer(
            child: CustomPaint(
                painter: _Leaders(layout.placed.values, lineColor))),
        for (final entry in layout.placed.entries)
          Positioned(
            key: ValueKey<T>(entry.key),
            left: entry.value.left,
            top: entry.value.top,
            width: entry.value.size.width,
            height: entry.value.size.height,
            child: RichText(
              text: spans[entry.key]!,
              softWrap: false,
              maxLines: 1,
              textDirection: direction,
              textScaler: scaler,
              locale: locale,
              textHeightBehavior: defaults.textHeightBehavior,
            ),
          ),
        if (overlayBuilder != null) overlayBuilder!(context, layout),
      ]);
    });
  }
}

final class _Leaders extends CustomPainter {
  _Leaders(this.items, this.color);

  final Iterable<LabelPlacement> items;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path();
    for (final item in items) {
      final first = item.leader.first;
      path.moveTo(first.x, first.y);
      for (final point in item.leader.skip(1)) {
        path.lineTo(point.x, point.y);
      }
    }
    canvas.drawPath(path, pen);
  }

  @override
  bool shouldRepaint(_Leaders oldDelegate) =>
      items != oldDelegate.items || color != oldDelegate.color;
}
