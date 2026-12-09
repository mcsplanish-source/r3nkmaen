import 'dart:io';

import 'package:eigene_app/data/paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Mit portable.txt liegen die Daten neben dem Programm', () {
    final exe = Directory.systemTemp.createTempSync('eigene_app_exe');
    final fallback = Directory.systemTemp.createTempSync('eigene_app_fb');
    addTearDown(() {
      exe.deleteSync(recursive: true);
      fallback.deleteSync(recursive: true);
    });
    var loc = DataLocation.resolve(exeDir: exe, fallback: fallback);
    expect(loc.portable, isFalse);
    expect(loc.directory.path, fallback.path);

    File('${exe.path}/portable.txt').writeAsStringSync('x');
    loc = DataLocation.resolve(exeDir: exe, fallback: fallback);
    expect(loc.portable, isTrue);
    expect(loc.directory.path, '${exe.path}/daten');

    // Android: kein Programmordner -> immer normaler Ordner
    expect(DataLocation.resolve(exeDir: null, fallback: fallback).portable, isFalse);
  });
}
