import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generate adhan raw sounds from embedded assets', () {
    final raw = Directory('android/app/src/main/res/raw')..createSync(recursive: true);
    File('${raw.path}/keep.xml').writeAsStringSync('<?xml version="1.0" encoding="utf-8"?>\n<resources xmlns:tools="http://schemas.android.com/tools" tools:keep="@raw/adhan_qatami,@raw/adhan_makkah,@raw/adhan_alafasy,@raw/takbirat_qatami,@raw/takbirat_makkah,@raw/takbirat_alafasy" />\n');
    const bitrates = [0,32,40,48,56,64,80,96,112,128,160,192,224,256,320,0];
    for (final voice in ['qatami','makkah','alafasy']) {
      final bytes = base64Decode(File('assets/adhan_$voice.b64').readAsStringSync().replaceAll(RegExp(r'\s'), ''));
      expect(bytes.length, greaterThan(100000), reason: voice);
      File('${raw.path}/adhan_$voice.mp3').writeAsBytesSync(bytes);
      var offset = 0;
      if (bytes.length > 10 && bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33) {
        offset = 10 + ((bytes[6] & 0x7f) << 21) + ((bytes[7] & 0x7f) << 14) + ((bytes[8] & 0x7f) << 7) + (bytes[9] & 0x7f);
      }
      var kbps = 64;
      for (var i = offset; i < bytes.length - 4 && i < offset + 4096; i++) {
        if (bytes[i] == 0xff && (bytes[i+1] & 0xe0) == 0xe0) {
          final idx = (bytes[i+2] >> 4) & 0x0f;
          if (idx > 0 && idx < 15) { kbps = bitrates[idx]; break; }
        }
      }
      final takbirBytes = (offset + (kbps * 1000 ~/ 8) * 28).clamp(0, bytes.length);
      File('${raw.path}/takbirat_$voice.mp3').writeAsBytesSync(bytes.sublist(0, takbirBytes));
    }
  });
}
