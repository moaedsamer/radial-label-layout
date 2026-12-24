# Radial label layout

Place labels around a circle in Flutter. When several anchors bunch up, the text fans out into two columns while the pointers stay on the dial.

[Interactive demo](https://takumi-dev.github.io/radial-label-layout/) · [Flutter example](example/lib/main.dart) · [日本語](README.ja.md) · [MIT](LICENSE)

![The same dial before and after arranging the callouts](docs/comparison.svg)

Useful for gauges, clocks and sky maps. Bring your own chart or use a plain circle. The package has no runtime dependencies outside the Flutter SDK.

## Try it

Open [docs/index.html](docs/index.html) locally in a browser, even offline. The demo uses the Dart layout algorithm compiled to JavaScript. The browser measures its own fonts, so text sizes can vary slightly from Flutter.

For the Flutter app, clone this repository and run the following from its root.

```sh
cd example
flutter pub get
flutter run -d chrome
```

## Add to an app

Flutter 3.24 or later and Dart 3.5 or later. Add this Git dependency to your app's pubspec, then run `flutter pub get`. Pin the Git ref to a commit for reproducible builds.

```yaml
dependencies:
  radial_label_layout:
    git: https://github.com/takumi-dev/radial-label-layout.git
```

```dart
import 'package:flutter/widgets.dart';
import 'package:radial_label_layout/radial_label_layout.dart';

const dial = SizedBox(
  width: 360,
  height: 210,
  child: RadialLabels<String>(
    radius: 60,
    labels: [
      RadialLabel.degrees('Start', -18, priority: 1),
      RadialLabel.degrees('Target', -14),
      RadialLabel.degrees('Peak', -10),
      RadialLabel.degrees('Reset', 167),
    ],
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xff143848)),
    ),
  ),
);
```

Give the widget bounded width and height. Your child gets a centered square of side `2 * radius`. Angles start at three o'clock and increase clockwise. The default constructor takes radians. Use `.degrees()` for degrees.

Use unique, stable IDs. For translated or repeated text, use numeric IDs with `labelText: (id) => names[id]!`. The widget measures each single-line label with the ambient text scale, direction and style.

## Get coordinates or build a legend

```dart
final result = layoutRadialLabels<String>(
  width: 320, height: 160, radius: 52,
  labels: const [
    RadialLabel.degrees('A', 8),
    RadialLabel.degrees('B', 10, priority: 1),
  ],
  measure: (id) => (width: 40.0, height: 18.0),
);
final a = result.placed['A']; // left, top, size and a three-point leader
final omitted = result.hidden; // ID -> tooWide or noVerticalSpace
```

With the widget, `overlayBuilder` receives this same result during layout. Return a badge or a legend from the builder. Avoid state changes inside it. Give users another way to read important hidden values.

| Option | Default | Effect |
| --- | ---: | --- |
| gap | 4 | Minimum vertical separation on one side |
| padding | 0 | Space reserved at every outer edge |
| leaderLength | 18 | Horizontal room for the diagonal connector segment |
| labelGap | 4 | Gap from connector end to text |
| priority | 0 | Higher values get first pick of available space |

A label can use at most `width / 2 - radius - padding - leaderLength - labelGap` horizontally. Reduce the radius or shorten the label if the result is `tooWide`. Duplicate IDs, nonfinite angles and invalid dimensions throw an ArgumentError.

## How it works

1. Split anchors into left and right columns. The top anchor goes right and the bottom anchor goes left.
2. Reserve space greedily by priority, with input order breaking ties. A tall label can displace several short ones.
3. Sort each column by anchor height. Subtract the heights and gaps of a tightly packed stack, then pool adjacent out-of-order offsets. Clamp each block to the available slack.

This minimizes squared vertical travel for the selected labels and fixed order. The algorithm takes O(n log n) time and O(n) space. It does not optimize the number of visible labels or animate changes. Identical anchors can share the start of a line.

[Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)

日本語概要 — 円周上に密集したラベルを2列で整え、配置できなかった項目と理由も返すFlutterパッケージです。
