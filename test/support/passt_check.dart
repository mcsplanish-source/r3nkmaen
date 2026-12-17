import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kurze Texte (Zahlen, Auswahlwerte, Chips, Tabellenzellen), die nicht in eine Zeile passen
/// und deshalb umbrechen, abgeschnitten oder mit „…“ gekürzt würden.
List<String> abgeschnitteneTexte(WidgetTester tester, {int maxLaenge = 24}) {
  final out = <String>[];
  void visit(RenderObject r) {
    if (r is RenderParagraph && r.attached && r.hasSize) {
      final t = r.text.toPlainText().trim();
      if (t.isNotEmpty && t.length <= maxLaenge && !t.contains('\n')) {
        final noetig = r.getMaxIntrinsicWidth(double.infinity);
        if (noetig > r.size.width + 0.5 || r.didExceedMaxLines) out.add(t);
      }
    }
    r.visitChildren(visit);
  }

  for (final v in tester.binding.renderViews) {
    visit(v);
  }
  return out;
}

/// Lädt eine Arial-gleiche Schrift (Liberation Sans) unter den Namen „Arial“ und „Roboto“,
/// damit Textbreiten im Test denen unter Windows und Android entsprechen (statt der Block-Testschrift).
Future<void> ladeEchteSchriften() async {
  if (_geladen) return;
  _geladen = true;
  for (final fam in ['Arial', 'Roboto']) {
    final l = FontLoader(fam);
    for (final f in ['LiberationSans-Regular.ttf', 'LiberationSans-Bold.ttf']) {
      final bytes = File('test/fonts/$f').readAsBytesSync();
      l.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    }
    await l.load();
  }
}

bool _geladen = false;
