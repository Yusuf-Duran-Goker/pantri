// Çalıştır: dart run tool/generate_icon.dart
// Gerekli: dart pub add image --dev (veya pubspec'e ekle)
//
// Bu script yeşil (#096447) arka plan üzerine beyaz fridge ikonu çizer.
// Sonuç: assets/icon/app_icon.png (1024x1024)

import 'dart:io';
import 'dart:math';

void main() {
  const size = 1024;
  final bytes = _createPng(size);

  final outFull = File('assets/icon/app_icon.png');
  final outFg = File('assets/icon/app_icon_foreground.png');

  outFull.writeAsBytesSync(bytes);
  outFg.writeAsBytesSync(bytes);

  stdout.writeln('✓ assets/icon/app_icon.png oluşturuldu ($size×$size)');
  stdout.writeln('Şimdi çalıştır: dart run flutter_launcher_icons');
}

/// Minimal PNG encoder — yeşil arka plan + basit fridge şekli
List<int> _createPng(int size) {
  // RGBA pixel buffer
  final pixels = List<int>.filled(size * size * 4, 0);

  const bgR = 0x09; const bgG = 0x64; const bgB = 0x47; // #096447
  const fgR = 0xFF; const fgG = 0xFF; const fgB = 0xFF; // white

  // Arka plan
  for (var i = 0; i < size * size; i++) {
    pixels[i * 4 + 0] = bgR;
    pixels[i * 4 + 1] = bgG;
    pixels[i * 4 + 2] = bgB;
    pixels[i * 4 + 3] = 255;
  }

  // Fridge gövdesi (yuvarlak dikdörtgen)
  final cx = size ~/ 2;
  final cy = size ~/ 2;
  final w = (size * 0.38).toInt();
  final h = (size * 0.52).toInt();
  final r = (size * 0.06).toInt();

  void setPixel(int x, int y) {
    if (x < 0 || x >= size || y < 0 || y >= size) return;
    final idx = (y * size + x) * 4;
    pixels[idx] = fgR;
    pixels[idx + 1] = fgG;
    pixels[idx + 2] = fgB;
    pixels[idx + 3] = 255;
  }

  bool inRRect(int x, int y, int x0, int y0, int x1, int y1, int rad) {
    if (x < x0 || x > x1 || y < y0 || y > y1) return false;
    if (x < x0 + rad && y < y0 + rad) {
      return pow(x - (x0 + rad), 2) + pow(y - (y0 + rad), 2) <= rad * rad;
    }
    if (x > x1 - rad && y < y0 + rad) {
      return pow(x - (x1 - rad), 2) + pow(y - (y0 + rad), 2) <= rad * rad;
    }
    if (x < x0 + rad && y > y1 - rad) {
      return pow(x - (x0 + rad), 2) + pow(y - (y1 - rad), 2) <= rad * rad;
    }
    if (x > x1 - rad && y > y1 - rad) {
      return pow(x - (x1 - rad), 2) + pow(y - (y1 - rad), 2) <= rad * rad;
    }
    return true;
  }

  final left   = cx - w ~/ 2;
  final right  = cx + w ~/ 2;
  final top    = cy - h ~/ 2;
  final bottom = cy + h ~/ 2;

  // Dış gövde
  for (var y = top; y <= bottom; y++) {
    for (var x = left; x <= right; x++) {
      if (inRRect(x, y, left, top, right, bottom, r)) {
        setPixel(x, y);
      }
    }
  }

  // Freezer bölümü (üst %35) — arka plan rengiyle doldur
  final divY = top + (h * 0.35).toInt();
  final thick = (size * 0.014).toInt();
  for (var y = top + thick; y < divY - thick; y++) {
    for (var x = left + thick; x < right - thick; x++) {
      if (inRRect(x, y, left + thick, top + thick, right - thick, divY - thick, max(0, r - thick))) {
        final idx = (y * size + x) * 4;
        pixels[idx] = bgR;
        pixels[idx + 1] = bgG;
        pixels[idx + 2] = bgB;
        pixels[idx + 3] = 255;
      }
    }
  }

  // Alt bölüm — arka plan rengiyle doldur
  for (var y = divY + thick; y < bottom - thick; y++) {
    for (var x = left + thick; x < right - thick; x++) {
      if (inRRect(x, y, left + thick, divY + thick, right - thick, bottom - thick, max(0, r - thick))) {
        final idx = (y * size + x) * 4;
        pixels[idx] = bgR;
        pixels[idx + 1] = bgG;
        pixels[idx + 2] = bgB;
        pixels[idx + 3] = 255;
      }
    }
  }

  // Tutamak çizgileri
  final handleX = cx + (w * 0.15).toInt();
  final handleW = (size * 0.018).toInt();
  // Üst tutamak
  for (var y = top + (h * 0.08).toInt(); y < top + (h * 0.22).toInt(); y++) {
    for (var x = handleX; x < handleX + handleW; x++) { setPixel(x, y); }
  }
  // Alt tutamak
  for (var y = divY + (h * 0.05).toInt(); y < divY + (h * 0.20).toInt(); y++) {
    for (var x = handleX; x < handleX + handleW; x++) { setPixel(x, y); }
  }

  return _encodePng(pixels, size, size);
}

// ── Minimal PNG encoder (zlib deflate yok — raw filter) ──────────────────────

List<int> _encodePng(List<int> rgba, int w, int h) {
  // PNG signature
  final sig = [137, 80, 78, 71, 13, 10, 26, 10];

  // IHDR
  final ihdr = _chunk('IHDR', [
    ..._int32(w), ..._int32(h),
    8, 2,  // bit depth=8, color type=2 (RGB)
    0, 0, 0
  ]);

  // IDAT — raw (uncompressed) using zlib stored blocks
  final scanlines = <int>[];
  for (var y = 0; y < h; y++) {
    scanlines.add(0); // filter type None
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      scanlines.add(rgba[i]);     // R
      scanlines.add(rgba[i + 1]); // G
      scanlines.add(rgba[i + 2]); // B
      // alpha ignored (RGB mode)
    }
  }

  final zlib = _zlibStore(scanlines);
  final idat = _chunk('IDAT', zlib);

  // IEND
  final iend = _chunk('IEND', []);

  return [...sig, ...ihdr, ...idat, ...iend];
}

List<int> _zlibStore(List<int> data) {
  // zlib header (CM=8, CINFO=1, FCHECK makes header % 31 == 0)
  final out = <int>[0x78, 0x01];
  const blockSize = 65535;
  var pos = 0;
  while (pos < data.length) {
    final end = min(pos + blockSize, data.length);
    final isLast = end == data.length;
    final chunk = data.sublist(pos, end);
    final len = chunk.length;
    out.add(isLast ? 0x01 : 0x00);     // BFINAL+BTYPE
    out.add(len & 0xFF);
    out.add((len >> 8) & 0xFF);
    out.add((~len) & 0xFF);
    out.add(((~len) >> 8) & 0xFF);
    out.addAll(chunk);
    pos = end;
  }
  // Adler-32 checksum
  var s1 = 1, s2 = 0;
  for (final b in data) {
    s1 = (s1 + b) % 65521;
    s2 = (s2 + s1) % 65521;
  }
  out.addAll(_int32((s2 << 16) | s1));
  return out;
}

List<int> _chunk(String type, List<int> data) {
  final typeBytes = type.codeUnits;
  final crcData = [...typeBytes, ...data];
  final crc = _crc32(crcData);
  return [..._int32(data.length), ...typeBytes, ...data, ..._int32(crc)];
}

List<int> _int32(int v) => [
  (v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF
];

int _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final b in data) {
    crc ^= b;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
