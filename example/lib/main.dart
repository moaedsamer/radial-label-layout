import 'dart:math' as math;
// Retain compatibility with Flutter releases before the Material package split.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:radial_label_layout/radial_label_layout.dart';

void main() => runApp(const MaterialApp(home: _Demo()));

class _Demo extends StatefulWidget {
  const _Demo();
  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  double count = 12;
  int preset = 0;
  static const titles = ['Sky', 'Clock', 'Gauge'];
  static const stars = [
    'Vega',
    'Altair',
    'Rigel',
    'Deneb',
    'Sirius',
    'Capella',
    'Fomalhaut',
    'Polaris',
    'Mizar',
    'Spica',
    'Arcturus',
    'Castor',
    'Alcor',
    'Pollux',
    'Bellatrix',
    'Mira',
    'Antares',
    'Diphda',
    'Izar',
    'Algol',
    'Maia',
    'Alcyone',
    'Regulus',
    'Atlas',
  ];

  String name(int n) => switch (preset) {
        1 => '${n.toString().padLeft(2, '0')}:00',
        2 => '${(n * 100 / (count - 1)).round()}%',
        _ => stars[n],
      };

  double degrees(int n) => switch (preset) {
        1 => n * 15.0 - 90,
        2 => n * 270 / (count - 1) + 135,
        _ => (n.isEven ? -1 : 1) * (12 + n * 7.3),
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xfff4f7fb),
        appBar: AppBar(title: const Text('Radial labels')),
        body: Center(
            child: SingleChildScrollView(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (var i = 0; i < 3; i++)
                        ButtonSegment(value: i, label: Text(titles[i])),
                    ],
                    selected: {preset},
                    onSelectionChanged: (s) => setState(() {
                          preset = s.first;
                          if (preset == 1) count = 24;
                        })),
                const SizedBox(height: 20),
                LayoutBuilder(builder: (context, box) {
                  final radius = math.min(115.0, box.maxWidth * 0.18);
                  final labels = [
                    for (var i = 0; i < count; i++)
                      RadialLabel.degrees(i, degrees(i),
                          priority: i == 0 ? 10 : 0)
                  ];
                  return SizedBox(
                      height: 340,
                      child: RadialLabels<int>(
                        radius: radius,
                        labels: labels,
                        labelText: name,
                        leaderLength: 14,
                        lineColor: const Color(0xff688a99),
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xff17384a)),
                        overlayBuilder: (context, result) => Center(
                            child: Text(
                                '${result.placed.length} / ${labels.length}',
                                semanticsLabel:
                                    '${result.placed.length} shown. Hidden: ${result.hidden.keys.map(name).join(', ')}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14))),
                        child: CustomPaint(painter: _Dial(labels)),
                      ));
                }),
                Slider(
                    value: count,
                    min: 4,
                    max: 24,
                    divisions: 20,
                    label: count.toInt().toString(),
                    onChanged: (n) =>
                        setState(() => count = n.roundToDouble())),
                const Text('The center shows how many labels fit.'),
              ])),
        ))),
      );
}

class _Dial extends CustomPainter {
  _Dial(this.labels);
  final List<RadialLabel<int>> labels;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xff15374c));
    final tick = Paint()..color = const Color(0xff5e8793);
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30;
      canvas.drawLine(center + Offset.fromDirection(a, radius * .87),
          center + Offset.fromDirection(a, radius * .92), tick);
    }
    final dot = Paint()..color = const Color(0xff42edcc);
    for (final label in labels) {
      canvas.drawCircle(
          center + Offset.fromDirection(label.radians, radius - 3), 2.6, dot);
    }
  }

  @override
  bool shouldRepaint(_Dial oldDelegate) => labels != oldDelegate.labels;
}
