import 'dart:js_interop';

import '../lib/geometry.dart';

@JS('solveRadial')
external set _export(JSFunction solve);

/// A tiny adapter so the web demo runs exactly the same Dart layout code.
void main() {
  _export = ((JSArray<JSNumber> angles, JSArray<JSNumber> widths,
      JSNumber height, JSNumber gap, JSNumber radius, JSNumber selected) {
    final a = angles.toDart;
    final w = widths.toDart;
    final result = layoutRadialLabels<int>(
      labels: [
        for (var i = 0; i < a.length; i++)
          RadialLabel.degrees(i, a[i].toDartDouble,
              priority: i == selected.toDartInt ? 1 : 0),
      ],
      measure: (i) => (width: w[i].toDartDouble, height: height.toDartDouble),
      width: 520,
      height: 400,
      radius: radius.toDartDouble,
      padding: 14,
      leaderLength: 26,
      labelGap: 6,
      gap: gap.toDartDouble,
    );
    return [
      for (var i = 0; i < a.length; i++)
        if (result.placed[i] case final p?)
          [
            p.left,
            p.top,
            for (final pt in p.leader) ...[pt.x, pt.y]
          ].jsify()
        else
          result.hidden[i]!.name.toJS
    ].toJS;
  }).toJS;
}
