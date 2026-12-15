import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generate launcher icon from assets/icon.b64', () {
    final b64 = File('assets/icon.b64').readAsStringSync().trim();
    final bytes = base64Decode(b64);
    expect(bytes.length, greaterThan(10000));
    final xxx = Directory('android/app/src/main/res/mipmap-xxxhdpi')
      ..createSync(recursive: true);
    File('${xxx.path}/ic_launcher_foreground.jpg').writeAsBytesSync(bytes);
    File('${xxx.path}/ic_launcher.jpg').writeAsBytesSync(bytes);
    final any = Directory('android/app/src/main/res/mipmap-anydpi-v26')
      ..createSync(recursive: true);
    const adaptive = '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n';
    File('${any.path}/ic_launcher.xml').writeAsStringSync(adaptive);
    File('${any.path}/ic_launcher_round.xml').writeAsStringSync(adaptive);
    final values = Directory('android/app/src/main/res/values')
      ..createSync(recursive: true);
    File('${values.path}/ic_launcher_background.xml').writeAsStringSync(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources><color name="ic_launcher_background">#075B43</color></resources>\n');
  });
}
