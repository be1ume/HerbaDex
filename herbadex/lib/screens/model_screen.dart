import 'package:flutter/material.dart';

import '../services.dart';
import '../widgets.dart';

class ModelScreen extends StatelessWidget {
  const ModelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    final info = s.modelInfo;
    final images = info['images'] as Map<String, dynamic>;
    final text = Theme.of(context).textTheme;
    String pct(Object? v) => v == null ? '–' : '${((v as num) * 100).toStringAsFixed(1)}%';

    Widget metric(String label, String value) => Card.filled(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: text.bodySmall),
              const SizedBox(height: 4),
              Text(value, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            ]),
          ),
        );

    Widget chart(String title, String asset) => Card.outlined(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                insetPadding: const EdgeInsets.all(8),
                child: InteractiveViewer(maxScale: 6, child: Image.asset(asset)),
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Row(children: [
                  Text(title, style: text.titleSmall),
                  const Spacer(),
                  const Icon(Icons.zoom_in, size: 18),
                ]),
              ),
              Image.asset(asset),
            ]),
          ),
        );

    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          const HerbaDexLogo(size: 40),
          const SizedBox(width: 10),
          Text('About the model', style: text.headlineSmall),
        ]),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.1,
          children: [
            metric('Test accuracy', pct(info['test_accuracy'])),
            metric('Macro F1-score', (info['macro_f1'] as num).toStringAsFixed(3)),
            metric('Plants', '40 + unknown'),
            metric('Model size', '${info['model_size_mb']} MB'),
            metric('"Not recognized" cutoff', '${(s.threshold * 100).round()}%'),
            metric('Unknown leaves rejected', pct(info['test_a_unknown_rejected'])),
          ],
        ),
        const SizedBox(height: 8),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('How it works', style: text.titleSmall),
              const SizedBox(height: 6),
              const Text('A MobileNetV3-Large convolutional neural network, pretrained on ImageNet and fine-tuned on Philippine '
                  'medicinal plant leaves. It runs entirely on this phone.'),
              const SizedBox(height: 8),
              Text('Images: ${images['train']} training · ${images['val']} validation · ${images['test']} test',
                  style: text.bodySmall),
              Text('Input: 224×224 colour photo, centre square', style: text.bodySmall),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        chart('Images per class', 'assets/model/images_per_class.png'),
        chart('Training curves', 'assets/model/training_curves.png'),
        chart('Confusion matrix (test set)', 'assets/model/confusion_matrix.png'),
        chart('Grad-CAM: where the model looks', 'assets/model/gradcam_examples.png'),
        const SizedBox(height: 8),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Credits', style: text.titleSmall),
              const SizedBox(height: 6),
              const Text('Leaf images: PhilMedic: Philippine Medicinal Plant Leaf Dataset, E. Custodio, Mendeley Data, 2024 '
                  '(CC BY 4.0).'),
              const SizedBox(height: 4),
              const Text('Unknown class: Flavia leaf dataset, S. G. Wu et al., IEEE ISSPIT 2007.'),
              const SizedBox(height: 4),
              const Text('Model: MobileNetV3, A. Howard et al., ICCV 2019.'),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        const Disclaimer(),
      ]),
    );
  }
}
