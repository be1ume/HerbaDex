import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services.dart';
import '../widgets.dart';
import 'scan.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenHistory;
  const HomeScreen({super.key, required this.onOpenHistory});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          const HerbaDexLogo(size: 52),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('HerbaDex', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text('40 Philippine medicinal plants · works offline', style: text.bodySmall),
          ]),
        ]),
        const SizedBox(height: 24),
        SizedBox(
          height: 140,
          child: FilledButton(
            style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScanGuideScreen())),
            child: const Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.photo_camera, size: 42),
              SizedBox(height: 8),
              Text('Scan a leaf', style: TextStyle(fontSize: 20)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => scanLeaf(context, ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Padding(padding: EdgeInsets.all(12), child: Text('Choose from gallery')),
        ),
        const SizedBox(height: 24),
        Row(children: [
          Text('Recent scans', style: text.titleMedium),
          const Spacer(),
          TextButton(onPressed: onOpenHistory, child: const Text('See all')),
        ]),
        ValueListenableBuilder<List<ScanEntry>>(
          valueListenable: s.history,
          builder: (context, history, _) {
            if (history.isEmpty) {
              return const Card.outlined(
                child: ListTile(
                  leading: Icon(Icons.eco_outlined),
                  title: Text('Scan your first leaf'),
                  subtitle: Text('Your results will appear here.'),
                ),
              );
            }
            return Column(children: [for (final e in history.take(3)) ScanTile(entry: e)]);
          },
        ),
        const SizedBox(height: 16),
        const Disclaimer(),
      ]),
    );
  }
}

/// One scan in a list (used on Home and History).
class ScanTile extends StatelessWidget {
  final ScanEntry entry;
  const ScanTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return Card.outlined(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(File(entry.imagePath), width: 48, height: 48, fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined)),
        ),
        title: Text(s.resultName(entry)),
        subtitle: Text('${(entry.top3.first.prob * 100).round()}% · ${formatDate(entry.time)} ${formatTime(entry.time)}'),
        trailing: entry.recognized
            ? (s.plants[entry.top3.first.index].toxic ? Icon(Icons.dangerous_outlined, color: Colors.red.shade700) : null)
            : Icon(Icons.help_outline, color: Colors.orange.shade800),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(entry: entry))),
      ),
    );
  }
}
