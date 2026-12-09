import 'dart:io';

import 'package:test/test.dart';
import 'package:youversion_platform_core/src/http/youversion_sdk_headers.dart';

void main() {
  test('youVersionSdkVersion matches the pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(pubspec)!.group(1);

    expect(youVersionSdkVersion, version);
  });
}
