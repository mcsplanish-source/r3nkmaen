import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show DebugCreator;
import 'package:flutter_test/flutter_test.dart';

/// Kurze Texte (Zahlen, Auswahlwerte, Chips, Tabellenzellen), die abgeschnitten, mit „…“ gekürzt
/// oder mitten im Wort umbrochen werden.
List<String> abgeschnitteneTexte(WidgetTester tester, {int maxLaenge = 24, bool mitHerkunft = false}) {
  final out = <String>[];
  void visit(RenderObject r) {
    if (r is RenderParagraph && r.attached && r.hasSize) {
      final t = r.text.toPlainText().trim();
      if (t.isNotEmpty && t.length <= maxLaenge && !t.contains('\n')) {
        // Abgeschnitten heißt: mit „…“ gekürzt bzw. nach maxLines abgeschnitten, oder ein einzelnes Wort
        // (z. B. „2026“, „September“) passt nicht in die Breite und wird mitten im Wort umbrochen.
        // Umbruch zwischen Wörtern bei genug Höhe ist in Ordnung.
        final noetig = r.getMinIntrinsicWidth(double.infinity);
        if (noetig > r.size.width + 0.5 || r.didExceedMaxLines) {
          out.add(mitHerkunft ? '$t [${_herkunft(r)} ${r.size.width.toStringAsFixed(0)}/${noetig.toStringAsFixed(0)}]' : t);
        }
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

String _herkunft(RenderObject r) {
  final c = r.debugCreator;
  if (c is! DebugCreator) return '';
  final namen = <String>[];
  c.element.visitAncestorElements((e) {
    final n = e.widget.runtimeType.toString();
    if (!n.startsWith('_') && !const {'Padding', 'Align', 'DefaultTextStyle', 'Semantics', 'MediaQuery', 'Builder', 'KeyedSubtree', 'Listener', 'MouseRegion', 'RepaintBoundary', 'AnimatedDefaultTextStyle', 'IconTheme', 'Container', 'ConstrainedBox', 'DecoratedBox', 'ExcludeSemantics', 'Text', 'RichText', 'Center', 'IndexedSemantics', 'NotificationListener<KeepAliveNotification>', 'AutomaticKeepAlive', 'KeepAlive', 'Actions', 'Focus', 'Shortcuts', 'GestureDetector', 'RawGestureDetector', 'MergeSemantics', 'Ink', 'Material', 'AnimatedPhysicalModel', 'PhysicalModel', 'CustomPaint', 'NotificationListener<LayoutChangedNotification>', 'AnimatedContainer', 'SizedBox', 'TextButton', 'InkWell', 'Opacity', 'IgnorePointer', 'ClipRect','Stack','Positioned','Flexible','Expanded','LayoutId','CustomMultiChildLayout','ConstrainedLayoutBuilder<BoxConstraints>','LayoutBuilder'}.contains(n)) {
      namen.add(n);
    }
    return namen.length < 4;
  });
  return namen.join('<');
}
