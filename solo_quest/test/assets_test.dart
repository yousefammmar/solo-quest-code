import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/companion/resolver.dart';

void main() {
  test('all 285 poses exist at one size with an alpha channel', () {
    expect(Companion.values.length * Pose.values.length, 285);
    for (final c in Companion.values) {
      for (final p in Pose.values) {
        final f = File(poseAsset(c, p));
        expect(f.existsSync(), isTrue, reason: f.path);
        final b = ByteData.sublistView(f.readAsBytesSync());
        expect((b.getUint32(16), b.getUint32(20)), (448, 448), reason: f.path);
        // Colour type 6 is RGBA; 3 is a palette, which needs a tRNS chunk.
        final type = b.getUint8(25);
        expect(type == 6 || (type == 3 && String.fromCharCodes(f.readAsBytesSync()).contains('tRNS')), isTrue, reason: '${f.path} type $type');
      }
    }
  });

  test('source sheets and design PDFs are not bundled', () {
    final all = Directory('assets').listSync(recursive: true).map((f) => f.path);
    expect(all.where((p) => p.endsWith('.pdf') || p.contains('sheet') || p.endsWith('atlas.json')), isEmpty);
    expect(all.where((p) => p.contains('companions/') && p.endsWith('.png')), hasLength(285));
  });
}
