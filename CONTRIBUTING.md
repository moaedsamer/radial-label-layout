# Contributing

Small examples and regression cases are welcome. Reproduce a problem with an angle list, label sizes and a canvas size. Use synthetic data. Keep the geometry layer independent of Flutter rendering.

Run these commands at the repository root.

```sh
flutter pub get
dart format lib test tool example/lib
dart analyze --fatal-infos
dart tool/verify.dart
flutter test
dart tool/build_demo.dart
```

The last command builds the standalone demo in docs. Regenerate it when you change the geometry or demo template. Keep generated JavaScript out of hand-written patches. For a widget change, exercise both normal and enlarged text. Please include an example of what changed and update the English README first.
