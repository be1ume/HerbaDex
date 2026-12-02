import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services.dart';
import '../widgets.dart';

/// Opens the camera or gallery, classifies the photo, then shows the result.
Future<void> scanLeaf(BuildContext context, ImageSource source) async {
  final XFile? photo;
  try {
    photo = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 95);
  } catch (e) {
    if (context.mounted) _snack(context, 'Could not open the ${source == ImageSource.camera ? 'camera' : 'gallery'}.');
    return;
  }
  if (photo == null || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 20),
          Expanded(child: Text('Identifying leaf…')),
        ]),
      ),
    ),
  );
  try {
    final entry = await AppServices.instance.classify(photo.path);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(entry: entry)));
  } catch (e) {
    if (!context.mounted) return;
    Navigator.of(context).pop();
    _snack(context, 'Could not read this photo. Try another one.');
  }
}

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

// ---------------------------------------------------------------- scan guide

class ScanGuideScreen extends StatelessWidget {
  const ScanGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget tip(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(icon, color: kGreen),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Before you scan')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        AspectRatio(
          aspectRatio: 1.4,
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  border: Border.all(color: kGreen, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: HerbaDexLogo(size: 110, background: false)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('HerbaDex reads the centre square of your photo.',
            textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        Card.filled(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              tip(Icons.filter_1, 'One leaf only, in the centre'),
              tip(Icons.description_outlined, 'Plain white or grey paper behind it'),
              tip(Icons.wb_sunny_outlined, 'Daylight, no flash, photo taken from above'),
              tip(Icons.zoom_in, 'Get close: the leaf should fill most of the frame'),
              tip(Icons.eco_outlined, 'Use a fresh green leaf, not a dry one'),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => scanLeaf(context, ImageSource.camera),
          icon: const Icon(Icons.photo_camera),
          label: const Padding(padding: EdgeInsets.all(12), child: Text('Take photo')),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => scanLeaf(context, ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Padding(padding: EdgeInsets.all(12), child: Text('Choose from gallery')),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- result

class ResultScreen extends StatelessWidget {
  final ScanEntry entry;
  const ResultScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    final top = s.plants[entry.top3.first.index];
    final toxicInTop3 = [
      for (final g in entry.top3)
        if (s.plants[g.index].toxic) s.plants[g.index]
    ];
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => s.shareResult(entry),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(aspectRatio: 1, child: Image.file(File(entry.imagePath), fit: BoxFit.cover)),
        ),
        const SizedBox(height: 4),
        Text('What the model saw (centre square, 224×224)', textAlign: TextAlign.center, style: text.bodySmall),
        const SizedBox(height: 14),
        if (entry.recognized) ...[
          Text(top.localName, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
          Text('${top.scientificName} · ${top.englishName}',
              style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        ] else ...[
          Row(children: [
            Icon(Icons.help_outline, color: Colors.orange.shade800),
            const SizedBox(width: 8),
            Text('Not recognized', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
          ]),
          const Text('This leaf may not be one of the 40 plants HerbaDex knows.'),
        ],
        const SizedBox(height: 12),
        if (toxicInTop3.isNotEmpty) ...[
          WarningBanner(entry.recognized && top.toxic
              ? '${top.localName} is POISONOUS. Do not eat or drink any preparation of this plant.'
              : 'Possible toxic plant: ${toxicInTop3.map((p) => p.localName).join(', ')} is among the matches. Do not use this leaf until an expert confirms it.'),
          const SizedBox(height: 12),
        ],
        Top3Card(entry: entry),
        const SizedBox(height: 8),
        if (entry.recognized)
          ...plantInfoSections(top).where((w) => w is! WarningBanner)
        else ...[
          const InfoSection(
            icon: Icons.tips_and_updates_outlined,
            title: 'Try again',
            text: 'Use one fresh leaf on plain paper, in daylight, and move closer so it fills the frame.',
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const ScanGuideScreen())),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Scan again'),
          ),
        ],
        const SizedBox(height: 16),
        const Disclaimer(),
      ]),
    );
  }
}
