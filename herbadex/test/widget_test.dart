import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:herbadex/services.dart';
import 'package:image/image.dart' as img;

void main() {
  test('prepareImage crops the centre square and returns raw 0-255 RGB', () {
    // 400x200 image: left half red, right half blue, a green square in the centre
    final src = img.Image(width: 400, height: 200);
    img.fill(src, color: img.ColorRgb8(255, 0, 0));
    img.fillRect(src, x1: 200, y1: 0, x2: 399, y2: 199, color: img.ColorRgb8(0, 0, 255));
    img.fillRect(src, x1: 150, y1: 50, x2: 250, y2: 150, color: img.ColorRgb8(0, 255, 0));
    final prepared = prepareImage(Uint8List.fromList(img.encodePng(src)));

    expect(prepared.pixels.length, kInputSize * kInputSize * 3);
    // centre pixel is green, raw (not normalized) values
    final c = ((kInputSize ~/ 2) * kInputSize + kInputSize ~/ 2) * 3;
    expect(prepared.pixels[c], lessThan(10));
    expect(prepared.pixels[c + 1], greaterThan(245));
    // left edge of the centre crop (x=100 in the source) is red: the outer 100 px on each side were cropped away
    final l = ((kInputSize ~/ 2) * kInputSize + 2) * 3;
    expect(prepared.pixels[l], greaterThan(245));
    expect(prepared.pixels[l + 2], lessThan(10));
    expect(prepared.jpeg, isNotEmpty);
  });

  test('formatTime uses a 12-hour clock', () {
    expect(formatTime(DateTime(2026, 11, 23, 15, 5)), '3:05 PM');
    expect(formatTime(DateTime(2026, 11, 23, 0, 30)), '12:30 AM');
    expect(formatDate(DateTime(2026, 1, 9)), '2026-01-09');
  });
}
