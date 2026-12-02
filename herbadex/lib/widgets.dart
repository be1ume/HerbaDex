import 'dart:math';

import 'package:flutter/material.dart';

import 'services.dart';

const kGreen = Color(0xFF3B6D11);
const kLightGreen = Color(0xFFEAF3DE);

// ---------------------------------------------------------------- malunggay logo

/// The HerbaDex logo: a malunggay leaf with leaflets of different sizes, tilted 45 degrees.
class HerbaDexLogo extends StatelessWidget {
  final double size;
  final bool background;
  const HerbaDexLogo({super.key, this.size = 40, this.background = true});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter(background));
}

class _LogoPainter extends CustomPainter {
  final bool background;
  _LogoPainter(this.background);

  // cx, cy, rx, ry, rotation in degrees (64x64 design grid)
  static const _leaflets = [
    [32.0, 8.5, 3.2, 4.4, 0.0], [26.6, 15.2, 3.4, 2.6, -30.0], [38.6, 17.0, 4.3, 3.2, 28.0],
    [24.4, 23.6, 5.3, 3.8, -22.0], [39.6, 25.6, 4.6, 3.4, 18.0], [22.9, 33.0, 6.3, 4.5, -14.0],
    [40.6, 34.8, 5.5, 4.0, 12.0], [24.6, 43.2, 5.0, 3.6, -8.0], [40.0, 44.6, 6.0, 4.3, 10.0],
    [27.4, 51.0, 3.0, 2.3, -5.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    if (background) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 60, 60), const Radius.circular(14)),
          Paint()..color = kLightGreen);
    }
    canvas
      ..translate(32, 32)
      ..rotate(pi / 4)
      ..scale(0.9)
      ..translate(-32, -33);
    final fill = Paint()..color = kGreen;
    canvas.drawPath(
        Path()
          ..moveTo(32, 58)
          ..cubicTo(31, 45, 33, 27, 32, 11),
        Paint()
          ..color = kGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round);
    for (final l in _leaflets) {
      canvas
        ..save()
        ..translate(l[0], l[1])
        ..rotate(l[4] * pi / 180)
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: l[2] * 2, height: l[3] * 2), fill)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.background != background;
}

// ---------------------------------------------------------------- confidence / top 3

class ConfidenceBar extends StatelessWidget {
  final double value;
  final Color color;
  const ConfidenceBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: 8,
          color: color,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      );
}

class Top3Card extends StatelessWidget {
  final ScanEntry entry;
  const Top3Card({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    final scheme = Theme.of(context).colorScheme;
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.recognized ? 'Top 3 matches' : 'Closest matches',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          for (var i = 0; i < entry.top3.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                SizedBox(width: 22, child: Text('${i + 1}', style: TextStyle(color: scheme.onSurfaceVariant))),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.displayName(entry.top3[i].index),
                        style: TextStyle(fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal)),
                    const SizedBox(height: 4),
                    ConfidenceBar(
                      value: entry.top3[i].prob,
                      color: i > 0
                          ? scheme.outline
                          : entry.recognized
                              ? kGreen
                              : Colors.orange.shade700,
                    ),
                  ]),
                ),
                SizedBox(
                  width: 52,
                  child: Text('${(entry.top3[i].prob * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal)),
                ),
              ]),
            ),
          const SizedBox(height: 6),
          Row(children: [
            Icon(entry.recognized ? Icons.check_circle_outline : Icons.info_outline,
                size: 16, color: entry.recognized ? kGreen : Colors.orange.shade800),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                entry.recognized
                    ? 'Confident: above the ${(s.threshold * 100).round()}% cutoff'
                    : 'Not sure: the top match is below the ${(s.threshold * 100).round()}% cutoff',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- banners and cards

class WarningBanner extends StatelessWidget {
  final String text;
  const WarningBanner(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.dangerous_outlined, color: Colors.red.shade800),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.w500))),
        ]),
      );
}

class InfoSection extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final bool caution;
  const InfoSection({super.key, required this.icon, required this.title, required this.text, this.caution = false});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: caution ? Colors.orange.shade800 : kGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(text),
            ]),
          ),
        ]),
      ),
    );
  }
}

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(Icons.health_and_safety_outlined, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'For learning only, not medical advice. Always confirm a plant with an expert and consult a health professional before use.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ]);
}

/// Plant info shown on the result and plant detail screens.
List<Widget> plantInfoSections(Plant p) => [
      if (p.toxic) ...[
        WarningBanner('${p.localName} is POISONOUS. ${p.caution}'),
        const SizedBox(height: 8),
      ],
      InfoSection(icon: Icons.local_florist_outlined, title: 'Traditional uses', text: p.uses),
      InfoSection(icon: Icons.soup_kitchen_outlined, title: 'Preparation', text: p.preparation),
      if (!p.toxic) InfoSection(icon: Icons.warning_amber_outlined, title: 'Caution', text: p.caution, caution: true),
      if (p.source.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text('Source: ${p.source}', style: const TextStyle(fontSize: 12)),
        ),
    ];
