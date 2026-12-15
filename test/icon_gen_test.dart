import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('generate launcher icon from assets/icon.b64', () {
    final bytes = base64Decode(File('assets/icon.b64').readAsStringSync().trim());
    final decoded = img.decodeImage(bytes);
    expect(decoded, isNotNull);
    final square = img.copyResizeCropSquare(decoded!, size: 432);
    final png = img.encodePng(square);
    final res = Directory('android/app/src/main/res');
    if (res.existsSync()) {
      for (final e in res.listSync(recursive: true)) {
        if (e is File && e.path.contains('ic_launcher') &&
            !e.path.endsWith('ic_launcher_background.xml')) {
          e.deleteSync();
        }
      }
    }
    final xxx = Directory('${res.path}/mipmap-xxxhdpi')..createSync(recursive: true);
    File('${xxx.path}/ic_launcher_foreground.png').writeAsBytesSync(png);
    File('${xxx.path}/ic_launcher.png').writeAsBytesSync(png);
    final any = Directory('${res.path}/mipmap-anydpi-v26')..createSync(recursive: true);
    const adaptive = '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n';
    File('${any.path}/ic_launcher.xml').writeAsStringSync(adaptive);
    File('${any.path}/ic_launcher_round.xml').writeAsStringSync(adaptive);
    final values = Directory('${res.path}/values')..createSync(recursive: true);
    File('${values.path}/ic_launcher_background.xml').writeAsStringSync(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources><color name="ic_launcher_background">#075B43</color></resources>\n');
  });
}
