import 'package:flutter/material.dart';

import '../services.dart';
import 'home_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This deletes all saved scans and their photos from this phone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) await AppServices.instance.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return SafeArea(
      child: ValueListenableBuilder<List<ScanEntry>>(
        valueListenable: s.history,
        builder: (context, history, _) {
          final recognized = history.where((e) => e.recognized).length;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 4),
              child: Row(children: [
                Text('History', style: Theme.of(context).textTheme.headlineSmall),
                const Spacer(),
                if (history.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear history',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmClear(context),
                  ),
              ]),
            ),
            if (history.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(children: [
                  Text('${history.length} scans · $recognized recognized · ${history.length - recognized} not recognized',
                      style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
            Expanded(
              child: history.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No scans yet. Scan a leaf and it will be saved here.', textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(12),
                      children: [for (final e in history) ScanTile(entry: e)],
                    ),
            ),
            if (history.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => s.exportHistoryCsv(),
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Export CSV'),
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
