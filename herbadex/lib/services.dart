import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

const int kInputSize = 224;

// ---------------------------------------------------------------- plants

class Plant {
  final int index; // model output index
  final int number; // class number 1-40 (41 = unknown)
  final String label, scientificName, localName, englishName;
  final bool toxic;
  final String uses, preparation, caution, source;
  final bool verified;

  const Plant({
    required this.index,
    required this.number,
    required this.label,
    required this.scientificName,
    required this.localName,
    required this.englishName,
    required this.toxic,
    this.uses = '',
    this.preparation = '',
    this.caution = '',
    this.source = '',
    this.verified = false,
  });

  bool get isUnknown => number == 41;
  String get thumbnail => 'assets/plants/${number.toString().padLeft(2, '0')}.jpg';
}

// ---------------------------------------------------------------- scan results

class Guess {
  final int index;
  final double prob;
  const Guess(this.index, this.prob);
}

class ScanEntry {
  final DateTime time;
  final String imagePath; // 224x224 crop the model saw
  final List<Guess> top3;
  final bool recognized;

  const ScanEntry({required this.time, required this.imagePath, required this.top3, required this.recognized});

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'image': imagePath,
        'recognized': recognized,
        'top3': [for (final g in top3) [g.index, g.prob]],
      };

  factory ScanEntry.fromJson(Map<String, dynamic> j) => ScanEntry(
        time: DateTime.parse(j['time'] as String),
        imagePath: j['image'] as String,
        recognized: j['recognized'] as bool,
        top3: [for (final g in j['top3'] as List) Guess((g[0] as num).toInt(), (g[1] as num).toDouble())],
      );
}

// ---------------------------------------------------------------- image preparation (runs in a background isolate)

class PreparedImage {
  final Float32List pixels; // 224*224*3, raw 0-255 (MobileNetV3 normalizes inside the model)
  final Uint8List jpeg; // the 224x224 crop, for display and history
  const PreparedImage(this.pixels, this.jpeg);
}

/// Same steps as the training notebook: upright -> centre square crop -> 224x224 -> raw RGB 0-255.
PreparedImage prepareImage(Uint8List bytes) {
  var image = img.decodeImage(bytes);
  if (image == null) throw const FormatException('Could not read this image.');
  image = img.bakeOrientation(image);
  final side = min(image.width, image.height);
  image = img.copyCrop(image,
      x: (image.width - side) ~/ 2, y: (image.height - side) ~/ 2, width: side, height: side);
  image = img.copyResize(image, width: kInputSize, height: kInputSize, interpolation: img.Interpolation.cubic);
  final pixels = Float32List(kInputSize * kInputSize * 3);
  var i = 0;
  for (var y = 0; y < kInputSize; y++) {
    for (var x = 0; x < kInputSize; x++) {
      final p = image.getPixel(x, y);
      pixels[i++] = p.r.toDouble();
      pixels[i++] = p.g.toDouble();
      pixels[i++] = p.b.toDouble();
    }
  }
  return PreparedImage(pixels, Uint8List.fromList(img.encodeJpg(image, quality: 92)));
}

// ---------------------------------------------------------------- app services (model + data + history)

class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  late final Interpreter _interpreter;
  late final List<Plant> plants; // indexed by model output index
  late final double threshold;
  late final int? unknownIndex;
  late final Map<String, dynamic> modelInfo;
  final ValueNotifier<List<ScanEntry>> history = ValueNotifier(const []);

  Future<void> load() async {
    _interpreter = await Interpreter.fromAsset('assets/model/leaf_classifier.tflite');
    modelInfo = jsonDecode(await rootBundle.loadString('assets/model/model_info.json')) as Map<String, dynamic>;
    threshold = (modelInfo['threshold'] as num).toDouble();
    unknownIndex = (modelInfo['unknown_index'] as num?)?.toInt();

    final info = jsonDecode(await rootBundle.loadString('assets/data/plant_info.json')) as Map<String, dynamic>;
    final lines = const LineSplitter().convert(await rootBundle.loadString('assets/model/plants.csv'));
    final list = <Plant>[];
    for (final line in lines.skip(1)) {
      if (line.trim().isEmpty) continue;
      final c = line.split(','); // index,label,number,scientific_name,local_name,english_name,toxic
      final number = int.parse(c[2]);
      final extra = info['$number'] as Map<String, dynamic>?;
      list.add(Plant(
        index: int.parse(c[0]),
        number: number,
        label: c[1],
        scientificName: c[3],
        localName: c[4],
        englishName: c[5],
        toxic: c[6].trim().toLowerCase() == 'true',
        uses: extra?['uses'] as String? ?? '',
        preparation: extra?['preparation'] as String? ?? '',
        caution: extra?['caution'] as String? ?? '',
        source: extra?['source'] as String? ?? '',
        verified: extra?['verified'] as bool? ?? false,
      ));
    }
    list.sort((a, b) => a.index.compareTo(b.index));
    plants = list;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('history');
    if (saved != null) {
      history.value = [
        for (final e in jsonDecode(saved) as List) ScanEntry.fromJson(e as Map<String, dynamic>)
      ];
    }
  }

  List<Plant> get medicinalPlants => plants.where((p) => !p.isUnknown).toList()
    ..sort((a, b) => a.localName.compareTo(b.localName));

  String displayName(int index) =>
      plants[index].isUnknown ? 'Unknown leaf' : plants[index].localName;

  /// Classify a photo and save it to history.
  Future<ScanEntry> classify(String photoPath) async {
    final bytes = await File(photoPath).readAsBytes();
    final prepared = await Isolate.run(() => prepareImage(bytes));

    final input = prepared.pixels.reshape([1, kInputSize, kInputSize, 3]);
    final output = [List<double>.filled(plants.length, 0)];
    _interpreter.run(input, output);
    final probs = output[0];

    final order = List<int>.generate(probs.length, (i) => i)..sort((a, b) => probs[b].compareTo(probs[a]));
    final top3 = [for (final i in order.take(3)) Guess(i, probs[i])];
    final recognized = top3.first.index != unknownIndex && top3.first.prob >= threshold;

    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/scans');
    await dir.create(recursive: true);
    final now = DateTime.now();
    final file = File('${dir.path}/${now.millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(prepared.jpeg);

    final entry = ScanEntry(time: now, imagePath: file.path, top3: top3, recognized: recognized);
    history.value = [entry, ...history.value];
    await _saveHistory();
    return entry;
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('history', jsonEncode([for (final e in history.value) e.toJson()]));
  }

  Future<void> clearHistory() async {
    for (final e in history.value) {
      final f = File(e.imagePath);
      if (await f.exists()) await f.delete();
    }
    history.value = const [];
    await _saveHistory();
  }

  String resultName(ScanEntry e) => e.recognized ? plants[e.top3.first.index].localName : 'Not recognized';

  /// Writes the history as a CSV file and opens the Android share sheet.
  Future<void> exportHistoryCsv() async {
    final b = StringBuffer('date,time,result,scientific_name,confidence_percent,guess_1,guess_2,guess_3\n');
    for (final e in history.value) {
      final p = plants[e.top3.first.index];
      final guesses = [for (final g in e.top3) '${displayName(g.index)} ${(g.prob * 100).round()}%'];
      b.writeln([
        formatDate(e.time),
        formatTime(e.time),
        resultName(e),
        e.recognized ? p.scientificName : '',
        (e.top3.first.prob * 100).toStringAsFixed(1),
        ...guesses,
      ].map(_csv).join(','));
    }
    final file = File('${(await getTemporaryDirectory()).path}/herbadex_history.csv');
    await file.writeAsString(b.toString());
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: 'HerbaDex scan history',
      text: 'HerbaDex scan history (${history.value.length} scans)',
    ));
  }

  Future<void> shareResult(ScanEntry e) async {
    final p = plants[e.top3.first.index];
    final text = e.recognized
        ? 'HerbaDex identified this leaf as ${p.localName} (${p.scientificName}) - ${(e.top3.first.prob * 100).round()}% confidence.'
        : 'HerbaDex could not recognize this leaf. Closest match: ${displayName(e.top3.first.index)} ${(e.top3.first.prob * 100).round()}%.';
    await SharePlus.instance.share(ShareParams(files: [XFile(e.imagePath)], text: text));
  }

  static String _csv(String s) => s.contains(',') || s.contains('"') ? '"${s.replaceAll('"', '""')}"' : s;
}

String formatDate(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}
