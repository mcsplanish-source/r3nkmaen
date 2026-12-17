import 'package:material_ui/material_ui.dart';

import '../logic/tab_layout.dart';
import 'services.dart';
import 'theme.dart';
import 'widgets.dart';

/// Ein Reiter einer Rubrik: feste Kennung, Beschriftung und Inhalt.
class TabSpec {
  const TabSpec(this.id, this.label, this.page);
  final String id;
  final String label;
  final Widget page;
}

/// Reiterleiste einer Rubrik mit einstellbarer Reihenfolge. Am Ende steht immer der Reiter
/// „Reiter anordnen“ (dort, wo früher „Übernahme“ stand). Die Wahl wird nur auf diesem Gerät gespeichert.
/// [wish] (optional): Wunsch von außen, einen Reiter zu öffnen, als Kennung; wird danach zurückgesetzt.
class OrderedTabs extends StatefulWidget {
  const OrderedTabs({super.key, required this.area, required this.specs, this.wish});
  final String area;
  final List<TabSpec> specs;
  final ValueNotifier<String?>? wish;

  @override
  State<OrderedTabs> createState() => _OrderedTabsState();
}

class _OrderedTabsState extends State<OrderedTabs> with TickerProviderStateMixin {
  late TabLayout _layout = TabLayout.standard(_ids);
  late TabController _tc;
  bool _loaded = false;

  List<String> get _ids => [for (final s in widget.specs) s.id];

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: _layout.visible.length + 1, vsync: this, initialIndex: _startIndex());
    widget.wish?.addListener(_wish);
    _wish();
  }

  int _startIndex() {
    final w = widget.wish?.value;
    final i = w == null ? -1 : _layout.visible.indexOf(w);
    return i < 0 ? 0 : i;
  }

  void _wish() {
    final w = widget.wish?.value;
    if (w == null) return;
    widget.wish!.value = null;
    final i = _layout.visible.indexOf(w);
    if (i >= 0 && i != _tc.index) _tc.animateTo(i);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    Services.of(context).repo.localValue(TabLayout.key(widget.area)).then((s) {
      if (!mounted || s == null) return;
      _apply(TabLayout.parse(s, _ids), keepArrange: false);
    });
  }

  @override
  void dispose() {
    widget.wish?.removeListener(_wish);
    _tc.dispose();
    super.dispose();
  }

  void _apply(TabLayout l, {required bool keepArrange}) {
    final onArrange = _tc.index == _tc.length - 1;
    final cur = _tc.index < _layout.visible.length ? _layout.visible[_tc.index] : null;
    final old = _tc;
    setState(() {
      _layout = l;
      final n = l.visible.length + 1;
      var idx = onArrange && keepArrange ? n - 1 : (cur == null ? 0 : l.visible.indexOf(cur));
      if (idx < 0) idx = 0;
      _tc = TabController(length: n, vsync: this, initialIndex: idx);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _save(TabLayout l) async {
    _apply(l, keepArrange: true);
    final repo = Services.of(context).repo;
    await repo.setLocalValue(TabLayout.key(widget.area), l.sameAs(_ids) ? '' : l.encode());
  }

  @override
  Widget build(BuildContext context) {
    final byId = {for (final s in widget.specs) s.id: s};
    final vis = _layout.visible;
    return Column(children: [
      Material(
        color: AppColors.card,
        child: TabBar(
          key: ValueKey('tabs-${widget.area}-${_layout.encode()}'),
          controller: _tc,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            for (final i in vis) Tab(text: byId[i]!.label),
            const Tab(text: 'Reiter anordnen'),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          key: ValueKey('view-${widget.area}-${_layout.encode()}'),
          controller: _tc,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final i in vis) byId[i]!.page,
            ReiterAnordnenPage(
              specs: widget.specs,
              layout: _layout,
              onChanged: _save,
            ),
          ],
        ),
      ),
    ]);
  }
}

/// Inhalt des Reiters „Reiter anordnen“: Reihenfolge ändern, Reiter ein- und ausblenden, zurücksetzen.
class ReiterAnordnenPage extends StatelessWidget {
  const ReiterAnordnenPage({super.key, required this.specs, required this.layout, required this.onChanged});
  final List<TabSpec> specs;
  final TabLayout layout;
  final void Function(TabLayout) onChanged;

  @override
  Widget build(BuildContext context) {
    final label = {for (final s in specs) s.id: s.label};
    final ids = [for (final s in specs) s.id];
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(
        title: 'Reiter anordnen',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Ordnen Sie die Reiter dieser Rubrik mit den Pfeilen. Mit dem Schalter blenden Sie einen Reiter aus oder '
              'wieder ein; seine Daten bleiben erhalten. „Reiter anordnen“ steht immer am Ende. Das gilt nur für dieses Gerät.'),
          const SizedBox(height: 8),
          for (final id in layout.order)
            ListTile(
              key: ValueKey('reiter-zeile-$id'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(label[id]!, style: TextStyle(color: layout.hidden.contains(id) ? AppColors.textDim : null)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Switch(
                  key: ValueKey('reiter-zeigen-$id'),
                  value: !layout.hidden.contains(id),
                  onChanged: (v) => onChanged(layout.withShown(id, v)),
                ),
                IconButton(
                  key: ValueKey('reiter-hoch-$id'),
                  tooltip: 'Nach vorn',
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: id == layout.order.first ? null : () => onChanged(layout.moved(id, -1)),
                ),
                IconButton(
                  key: ValueKey('reiter-runter-$id'),
                  tooltip: 'Nach hinten',
                  icon: const Icon(Icons.arrow_downward),
                  onPressed: id == layout.order.last ? null : () => onChanged(layout.moved(id, 1)),
                ),
              ]),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('reiter-zuruecksetzen'),
              onPressed: layout.sameAs(ids) ? null : () => onChanged(TabLayout.standard(ids)),
              child: const Text('Zurücksetzen'),
            ),
          ),
        ]),
      ),
    ]);
  }
}
