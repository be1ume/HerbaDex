import 'package:flutter/material.dart';

import '../services.dart';
import '../widgets.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final plants = AppServices.instance.medicinalPlants
        .where((p) => q.isEmpty ||
            p.localName.toLowerCase().contains(q) ||
            p.scientificName.toLowerCase().contains(q) ||
            p.englishName.toLowerCase().contains(q))
        .toList();
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SearchBar(
            hintText: 'Search 40 plants',
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: plants.length,
            itemBuilder: (context, i) {
              final p = plants[i];
              return Card.outlined(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(p.thumbnail, width: 52, height: 52, fit: BoxFit.cover),
                  ),
                  title: Text(p.localName),
                  subtitle: Text('${p.scientificName} · ${p.englishName}', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: p.toxic
                      ? Chip(
                          label: const Text('Toxic'),
                          labelStyle: TextStyle(color: Colors.red.shade900, fontSize: 12),
                          backgroundColor: Colors.red.shade50,
                          side: BorderSide(color: Colors.red.shade200),
                          visualDensity: VisualDensity.compact,
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: p))),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class PlantDetailScreen extends StatelessWidget {
  final Plant plant;
  const PlantDetailScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(plant.localName)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(aspectRatio: 1, child: Image.asset(plant.thumbnail, fit: BoxFit.cover)),
        ),
        const SizedBox(height: 4),
        Text('Sample photo from the PhilMedic dataset', textAlign: TextAlign.center, style: text.bodySmall),
        const SizedBox(height: 14),
        Text(plant.localName, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
        Text('${plant.scientificName} · ${plant.englishName}', style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        Text('Class ${plant.number} of 40', style: text.bodySmall),
        const SizedBox(height: 12),
        ...plantInfoSections(plant),
        const SizedBox(height: 16),
        const Disclaimer(),
      ]),
    );
  }
}
