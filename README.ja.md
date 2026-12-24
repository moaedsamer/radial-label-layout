# Radial label layout

[English](README.md) · [デモ](https://takumi-dev.github.io/radial-label-layout/) · [Flutterのサンプル](example/lib/main.dart)

時計や計器のラベルを左右に振り分け、重ならないように配置します。中央には独自のグラフや画像を置けます。Flutter SDK以外の実行時依存はありません。

## 使い方

1. [英語版の導入例](README.md#add-to-an-app)をpubspec.yamlに追加して `flutter pub get` を実行します。
2. 幅と高さが決まる領域に `RadialLabels` を置きます。角度は右が0度で時計回りです。
3. 同じ表示名があるときは一意のIDを付け、`labelText` で表示名に変換します。

```dart
const dial = SizedBox(
  width: 360, height: 200,
  child: RadialLabels<String>(
    radius: 60,
    labels: [
      RadialLabel.degrees('開始', -20),
      RadialLabel.degrees('目標', -18, priority: 1),
      RadialLabel.degrees('上限', -16),
    ],
  ),
);
```

スペースが足りない場合は優先度、次に入力順で表示対象を決めます。独自に描くときは `layoutRadialLabels` に文字の幅と高さを渡します。`placed` は座標と引き出し線、`hidden` は横幅不足か縦の空き不足かをIDごとに返します。非表示の重要な項目は別の一覧でも表示してください。

ダウンロードした `docs/index.html` はオフラインでも動きます。Flutter版は `example` で `flutter pub get` と `flutter run -d chrome` を実行してください。
