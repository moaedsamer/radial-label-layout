# Flutter demo

From this directory run `flutter pub get` and `flutter run -d chrome`. Switch between a star dial, a clock and a gauge. Adjust the number of labels or change the system text scale to exercise overflow. All angles in the star dial are illustrative.

## Converting 12-hour clock times to radial angles

The demo in `lib/main.dart` plots a 24-hour clock (`n * 15.0 - 90`). Because `RadialLabel.degrees` starts at `0°` (three o'clock) and increases clockwise, a 12-hour face (`30°` per hour, `0.5°` per minute) subtracts `90°` to put 12:00 at the top. Give each entry a unique, stable ID (even when labels share display text, format them via `labelText`).

```dart
import 'package:radial_label_layout/geometry.dart';

/// Converts a 12-hour clock time to clockwise degrees from three o'clock.
double clock12Degrees(int hour, int minute) =>
    ((hour % 12) + minute / 60) * 30 - 90;

List<RadialLabel<String>> buildClockLabels() => [
      RadialLabel.degrees('noon', clock12Degrees(12, 0)),
      RadialLabel.degrees('three', clock12Degrees(3, 0)),
      RadialLabel.degrees('six_thirty', clock12Degrees(6, 30)),
    ];
```

Expected results:

| Time | Degrees | Anchor position | Column |
| --- | ---: | --- | --- |
| `12:00` | `-90.0°` | Top of the dial (12 o'clock) | Right column (top vertical anchor snaps right) |
| `03:00` | `0.0°` | Right of the dial (3 o'clock) | Right column |
| `06:30` | `105.0°` | Bottom-left of the dial (halfway past 6 o'clock) | Left column |
