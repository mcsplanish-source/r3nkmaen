import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/finance_repo.dart';
import 'backup_actions.dart';
import 'search_page.dart';
import 'jahreswechsel_card.dart';
import '../data/reiten_repo.dart';
import '../logic/finance.dart';
import '../logic/finance_report.dart';
import '../logic/car.dart';
import '../logic/medical.dart';
import 'finanzen/fin_widgets.dart';
import 'haushalt/med_page.dart' show medSettings;
import '../data/haushalt_repo.dart';
import '../data/kalender_repo.dart';
import '../logic/kalender/day.dart';
import '../logic/kalender/termin.dart';
import 'kalender/termin_edit.dart';
import '../logic/dates.dart';
import '../logic/holidays.dart';
import '../logic/home_layout.dart';
import '../logic/plan_anzeige.dart';
import 'sport/sport_overview.dart' show PlanEintrag, PlanScope;
import '../logic/work.dart' show hhmm;
import '../ui/services.dart';
import '../ui/figuren.dart';
import '../ui/theme.dart';
import '../ui/horseshoe.dart';
import '../ui/widgets.dart';
import 'arbeit/work_scope.dart';
import 'finanzen/bookings_page.dart';
import 'reiten/horses_page.dart';
import 'reiten/rides_page.dart';
import 'tasks_page.dart';
import '../platform/phone_bridge.dart';
import 'rueckblick_page.dart';
import 'finanzen/finanzen_page.dart';

/// Startseite: Heute, Hinweise, Zuletzt, Schnellknöpfe. Passt auf eine Seite.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.goTo});

  /// Wechselt den Bereich (Index wie in der Navigation).
  final void Function(int index) goTo;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  void Function(int index) get goTo => widget.goTo;
  bool loaded = false;
  static const _bridge = PhoneBridge();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _zielOeffnen());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _zielOeffnen();
  }

  /// Schnellknopf des Übersichts-Widgets: öffnet das passende Formular.
  Future<void> _zielOeffnen() async {
    if (!_bridge.available) {
      return;
    }
    final ziel = await _bridge.takeTarget();
    if (!mounted || ziel == null) {
      return;
    }
    switch (ziel) {
      case 'termin':
        await editTermin(context);
      case 'aufgabe':
        await editTask(context);
      case 'buchung':
        await openBooking(context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      loaded = true;
      Services.of(context).repo.localValue(HomeLayout.key).then((v) {
        HomeLayout.current.value = HomeLayout.parse(v);
      }).catchError((_) {});
      final repo = Services.of(context).repo;
      Future.wait([repo.localValue(PlanAnzeige.keyStart), repo.localValue(PlanAnzeige.keyHinweise)]).then((v) {
        PlanAnzeige.current.value = PlanAnzeige.parse(v[0], v[1]);
      }).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final now = DateTime.now();
    final holiday = Holidays.nameOf(now);
    final nextHoliday = _nextHoliday(now);
    return StreamBuilder<List<Task>>(
      stream: repo.watchTasks(),
      builder: (context, snap) {
        final tasks = snap.data ?? const <Task>[];
        final open = tasks.where((t) => t.status != 'erledigt').toList();
        final overdue = open.where((t) => taskUrgency(t, now) == 3).toList();
        final soon = open.where((t) => taskUrgency(t, now) == 1).toList();
        final recent = tasks.take(5).toList();
        return Column(children: [
          const JahreswechselCard(),
          const Padding(padding: EdgeInsets.fromLTRB(12, 12, 12, 0), child: BackupReminder()),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: TextField(
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Suchen in Buchungen, Pferden, Aufgaben, Übungen …',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchPage())),
            ),
          ),
          if (AppStil.figurenSichtbar)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: FigurBanner(Figur.start),
            ),
          Expanded(child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth > 760;
            final all = <HomeCard, Widget>{
              HomeCard.heute: SectionCard(
                title: 'Heute',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      longDateFmt.format(now),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (holiday != null)
                      AmpelChip('Feiertag: $holiday', level: 0),
                    if (holiday == null && nextHoliday != null)
                      Text(
                        'Nächster Feiertag: ${nextHoliday.$2} am ${dateFmt.format(nextHoliday.$1)}',
                        style: TextStyle(color: AppColors.textDim),
                      ),
                    const SizedBox(height: 8),
                    const _TodayDetails(),
                  ],
                ),
              ),
              HomeCard.woche: const SectionCard(title: 'Die nächsten 7 Tage', child: _WeekOverview()),
              HomeCard.hinweise: _HintsCard(overdue: overdue, soon: soon),
              HomeCard.zuletzt: SectionCard(
                title: 'Zuletzt',
                accent: AppColors.petrolDark,
                child: recent.isEmpty
                    ? const Text('Noch keine Einträge.')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final t in recent)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• ${t.title}  (${t.area})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
              ),
              HomeCard.schnell: SectionCard(
                title: 'Schnell',
                accent: AppColors.petrolDark,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: const Text('＋ Termin'),
                      onPressed: () => editTermin(context),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add_task),
                      label: const Text('＋ Aufgabe'),
                      onPressed: () => editTask(context),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.euro),
                      label: const Text('＋ Buchung'),
                      onPressed: () => openBooking(context),
                    ),
                    OutlinedButton.icon(
                      icon: const HorseshoeIcon(),
                      label: const Text('＋ Reiteinheit'),
                      onPressed: () => openRide(context),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.history),
                      label: const Text('Rückblick'),
                      onPressed: _rueckblick,
                    ),
                    for (final b in [
                      (Icons.directions_run, 'Sport', 5),
                      (Icons.euro, 'Finanzen', 6),
                      (Icons.work_outline, 'Arbeit', 7),
                      (Icons.home_outlined, 'Haushalt', 8),
                    ])
                      OutlinedButton.icon(
                        icon: Icon(b.$1),
                        label: Text(b.$2),
                        onPressed: () => goTo(b.$3),
                      ),
                  ],
                ),
              ),
              HomeCard.finanzen: _FinanceCard(onTap: () => goTo(6)),
              HomeCard.rueckblick: RueckblickKarte(onOeffnen: _rueckblick),
            };
            return ValueListenableBuilder<HomeLayout>(
              valueListenable: HomeLayout.current,
              builder: (context, layout, _) {
                final cards = [for (final c in layout.visible) all[c]!];
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: wide
                      ? Column(
                          children: [
                            for (final row in _rows(layout.visible)) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < row.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 12),
                                    Expanded(child: all[row[i]]!),
                                  ],
                                  if (row.length == 1 && row.first != HomeCard.schnell && row.first != HomeCard.finanzen) ...[
                                    const SizedBox(width: 12),
                                    const Expanded(child: SizedBox()),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        )
                      : Column(
                          children: [
                            for (final c in cards) ...[
                              c,
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
                );
              },
            );
          },
        )),
        ]);
      },
    );
  }

  /// Öffnet den Rückblick; „Zu den Sparzielen“ springt dort nach Finanzen → Sparziele.
  void _rueckblick() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (c) => RueckblickPage(zuSparzielen: () {
          Navigator.of(c).pop();
          FinanzenPage.tab.value = FinanzenPage.sparzieleTab;
          goTo(6);
        }),
      ));

  /// Breite Ansicht: zwei Karten nebeneinander, „Schnell“ steht allein in voller Breite.
  static List<List<HomeCard>> _rows(List<HomeCard> cards) {
    final rows = <List<HomeCard>>[];
    for (final c in cards) {
      final last = rows.isEmpty ? null : rows.last;
      if (c != HomeCard.schnell && last != null && last.length == 1 && last.first != HomeCard.schnell) {
        last.add(c);
      } else {
        rows.add([c]);
      }
    }
    return rows;
  }

  (DateTime, String)? _nextHoliday(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final all =
        [
            ...Holidays.forYear(now.year).entries,
            ...Holidays.forYear(now.year + 1).entries,
          ].where((e) => e.key.isAfter(today)).toList()
          ..sort((a, b) => a.key.compareTo(b.key));
    return all.isEmpty ? null : (all.first.key, all.first.value);
  }
}

/// Hinweise: überfällige und bald fällige Aufgaben und Gesundheitstermine der Pferde.
class _HintsCard extends StatelessWidget {
  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  const _HintsCard({required this.overdue, required this.soon});
  final List<Task> overdue;
  final List<Task> soon;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return _PlanFeed(
      hinweise: true,
      builder: (context, plan) => StreamBuilder<List<Vehicle>>(
      stream: repo.watchVehicles(),
      builder: (context, vs) => StreamBuilder<List<MedBill>>(
        stream: repo.watchMedBills(),
        builder: (context, ms) => StreamBuilder<Map<String, String>>(
          stream: repo.watchSettings(),
          builder: (context, st) {
          final hh = haushaltHints(vs.data ?? const [], ms.data ?? const [], DateTime.now(), medSettings(st.data ?? const {}));
          return StreamBuilder<List<Horse>>(
      stream: repo.watchHorses(),
      builder: (context, hs) => StreamBuilder<List<HorseHealthData>>(
        stream: repo.watchAllHealth(),
        builder: (context, hl) {
          final now = DateTime.now();
          final names = {
            for (final h in hs.data ?? const <Horse>[])
              if (h.status != 'ehemalig') h.id: h.name,
          };
          final health =
              <
                (
                  String,
                  HorseHealthData,
                  ({DateTime? due, int level, String text}),
                )
              >[];
          for (final h in hl.data ?? const <HorseHealthData>[]) {
            final n = names[h.horseId];
            if (n == null) continue;
            final st = healthStatus(h, now);
            if (st.due != null && st.level >= 2) health.add((n, h, st));
          }
          health.sort((a, b) => a.$3.due!.compareTo(b.$3.due!));
          final empty = overdue.isEmpty &&
              soon.isEmpty &&
              health.isEmpty &&
              hh.isEmpty &&
              planOffenHinweis([for (final p in plan) p.date], _iso(now)) == null;
          Widget line(Widget chip, String text) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                chip,
                const SizedBox(width: 8),
                Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
              ],
            ),
          );
          return StreamBuilder<List<Conflict>>(
            stream: Services.of(context).sync.watchConflicts(),
            builder: (context, cs) => FutureBuilder<int?>(
              future: Services.of(context).sync.lastSyncMs(),
              builder: (context, ls) {
                final conflicts = cs.data?.length ?? 0;
                final last = ls.data;
                final days = last == null
                    ? 0
                    : DateTime.now()
                          .difference(DateTime.fromMillisecondsSinceEpoch(last))
                          .inDays;
                final syncOld = last != null && days > 7;
                return SectionCard(
                  title: 'Hinweise',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (empty && conflicts == 0 && !syncOld)
                        const AmpelChip('Alles in Ordnung', level: 0),
                      for (final t in overdue.take(3))
                        line(const AmpelChip('überfällig', level: 3), t.title),
                      for (final t in soon.take(3))
                        line(
                          AmpelChip(
                            'bis ${dateFmt.format(parseIso(t.dueOn)!)}',
                            level: 1,
                          ),
                          t.title,
                        ),
                      if (planOffenHinweis([for (final p in plan) p.date], _iso(now)) case final o?)
                        line(
                          AmpelChip('offen', level: 1),
                          '${o.anzahl} geplante Sporteinheit${o.anzahl == 1 ? '' : 'en'} nicht nachgetragen (seit ${dateFmt.format(DateTime.parse(o.aeltester))})',
                        ),
                      for (final x in health.take(4))
                        line(
                          AmpelChip(x.$3.text, level: x.$3.level),
                          '${x.$1}: ${x.$2.kind}',
                        ),
                      if (conflicts > 0)
                        line(
                          const AmpelChip('Abgleich', level: 2),
                          '$conflicts offene Konflikte, siehe Einstellungen',
                        ),
                      for (final h in hh) line(AmpelChip(h.chip, level: h.level), h.text),
                      if (syncOld)
                        line(
                          AmpelChip('vor $days Tagen', level: 1),
                          'letzter Geräte-Abgleich',
                        ),
                      if (overdue.length + soon.length > 6)
                        const Text('… weitere in der Aufgabenliste'),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
          },
        ),
      ),
    ));
  }
}

/// Hinweise aus dem Haushalt: TÜV/HU der Fahrzeuge und Fristen der Arztrechnungen.
List<({int level, String chip, String text})> haushaltHints(
    List<Vehicle> vehicles, List<MedBill> bills, DateTime today, ({int months, int warn}) st) {
  final out = <({int level, String chip, String text})>[];
  for (final v in vehicles) {
    final t = CarFigures(v, const [], today).tuvStatus(today);
    if (t != null && t.level > 0) out.add((level: t.level, chip: 'TÜV', text: '${v.name}: TÜV / HU ${t.text}'));
  }
  final m = MedSummary(bills, today, fristMonths: st.months, warn: st.warn);
  for (final f in m.figures.where((f) => f.needsAttention)) {
    out.add((
      level: f.level,
      chip: f.status == 'Frist abgelaufen' ? 'Frist abgelaufen' : 'Frist beachten',
      text: 'Arztrechnung „${f.b.title}“: Erstattung offen, Frist ${f.deadline == null ? '?' : '${f.deadline!.day}.${f.deadline!.month}.${f.deadline!.year}'}',
    ));
  }
  return out;
}

/// Finanzen: laufender Monat auf einen Blick (nur wenn Buchungen vorhanden sind).
class _FinanceCard extends StatelessWidget {
  const _FinanceCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Booking>>(
      stream: repo.watchAllBookings(),
      builder: (context, snap) {
        final all = snap.data ?? const <Booking>[];
        if (all.isEmpty) return const SizedBox.shrink();
        return StreamBuilder<List<Entry>>(
          stream: repo.watchBudgets(),
          builder: (context, bs) {
            final today = DateTime.now();
            final f = FinFilter(year: today.year, month: today.month);
            final s = summarize(all, f, today);
            final budgets = FinRules.budgetOn ? FinanzenRepo.budgetMap(bs.data ?? const []) : <String, double>{};
            final total = budgets.values.fold<double>(0, (a, b) => a + b);
            final over = budgetRows(all, budgets, f.copyWith(month: () => null), today)
                .where((r) => r.level > 0)
                .length;
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: InkWell(
                onTap: onTap,
                child: SectionCard(
                  title: 'Finanzen ${monthNames[today.month - 1]}',
                  accent: AppColors.petrolDark,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 16, runSpacing: 4, children: [
                      Text('Einnahmen ${fmtEur(s.income)}'),
                      Text('Ausgaben ${fmtEur(s.expenses)}'),
                      Text('Überschuss ${fmtEur(s.surplus, sign: true)}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: s.surplus >= 0 ? AppColors.positive : AppColors.redText)),
                    ]),
                    if (total > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                            'Monatsbudget ${fmtEur(total)}: ${fmtPct(s.expenses / total)} verbraucht'
                            '${over > 0 ? ' · $over Kategorien im Jahr knapp oder überschritten' : ''}',
                            style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                      ),
                  ]),
                ),
              ),
            );
          },
        );
      },
    );
  }
}


/// Heutiger Dienst und die nächsten Termine aus dem Kalender.
class _TodayDetails extends StatelessWidget {
  const _TodayDetails();

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = addDays(today, 7);
    return _PlanFeed(
      builder: (context, plan) => WorkScope(
      builder: (context, work) => StreamBuilder<List<Task>>(
        stream: repo.watchTasks(),
        builder: (context, ts) => StreamBuilder<List<Vehicle>>(
          stream: repo.watchVehicles(),
          builder: (context, vs) => StreamBuilder<List<Horse>>(
            stream: repo.watchHorses(),
            builder: (context, hs) => StreamBuilder<List<HorseDay>>(
              stream: repo.watchHorseDays(_iso(today), _iso(end)),
              builder: (context, hd) => StreamBuilder<List<Termin>>(
                stream: repo.watchTermine(),
                builder: (context, tm) {
                final d = work.day(today);
                final horses = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
                final items = <(String, String)>[]; // (iso, Text)
                // Echte Termine zuerst (heute bis in 7 Tagen), mit Uhrzeit.
                final tdays = termineByDay(tm.data ?? const [], Day.fromDateTime(today), Day.fromDateTime(end));
                for (final e in tdays.entries) {
                  for (final t in e.value) {
                    items.add((e.key, '${terminZeit(t, on: Day.parse(e.key))} ${t.title}'));
                  }
                }
                for (final t in ts.data ?? const <Task>[]) {
                  if (t.status != 'erledigt' && t.dueOn != null && t.dueOn!.compareTo(_iso(today)) >= 0 && t.dueOn!.compareTo(_iso(end)) <= 0) {
                    items.add((t.dueOn!, 'Aufgabe: ${t.title}'));
                  }
                }
                for (final v in vs.data ?? const <Vehicle>[]) {
                  final due = v.tuvDue;
                  if (due != null && due.compareTo(_iso(today)) >= 0 && due.compareTo(_iso(end)) <= 0) {
                    items.add((due, 'TÜV/HU fällig: ${v.name}'));
                  }
                }
                for (final h in hd.data ?? const <HorseDay>[]) {
                  if (h.deleted) continue;
                  items.add((h.date, 'Pferd: ${horses[h.horseId] ?? 'Pferd'}'));
                }
                {
                  for (final p in plan) {
                    if (p.date.compareTo(_iso(today)) >= 0 && p.date.compareTo(_iso(end)) <= 0) {
                      items.add((p.date, 'Sport geplant: ${p.text}'));
                    }
                  }
                }
                for (var i = 1; i <= 7; i++) {
                  final day = addDays(today, i);
                  final name = Holidays.nameOf(day);
                  if (name != null) items.add((_iso(day), 'Feiertag: $name'));
                }
                // stabil sortieren: innerhalb eines Tages bleibt die Reihenfolge (Termine nach Uhrzeit)
                final order = {for (var i = 0; i < items.length; i++) items[i]: i};
                items.sort((a, b) {
                  final c = a.$1.compareTo(b.$1);
                  return c != 0 ? c : order[a]!.compareTo(order[b]!);
                });
                String when(String iso) {
                  final dt = DateTime.parse(iso);
                  final diff = daysBetween(today, dt);
                  if (diff == 0) return 'Heute';
                  if (diff == 1) return 'Morgen';
                  return '${const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'][dt.weekday - 1]} ${dateFmt.format(dt)}';
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 4, children: [
                      Text('Dienst: ', style: TextStyle(color: AppColors.textDim)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.dienst(d.dienst) ?? AppColors.card,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(d.dienst,
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text)),
                      ),
                      if (d.soll > 0 || d.ist > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('Soll ${hhmm(d.soll)}', style: TextStyle(color: AppColors.textDim)),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    Text('Nächste Termine', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (items.isEmpty)
                      Text('In den nächsten 7 Tagen steht nichts an.', style: TextStyle(color: AppColors.textDim))
                    else
                      for (final it in items.take(8))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('${when(it.$1)}: ${it.$2}',
                              overflow: TextOverflow.ellipsis),
                        ),
                  ],
                );
              },
              ),
            ),
          ),
        ),
      ),
    ));
  }
}


/// Liefert die geplanten Sporteinheiten, aber nur wenn sie auf der Startseite gezeigt werden sollen (sonst leer).
class _PlanFeed extends StatelessWidget {
  const _PlanFeed({required this.builder, this.hinweise = false});
  final Widget Function(BuildContext context, List<PlanEintrag> plan) builder;
  final bool hinweise;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PlanAnzeige>(
        valueListenable: PlanAnzeige.current,
        builder: (context, p, _) => (hinweise ? p.hinweise : p.start) ? PlanScope(builder: builder) : builder(context, const <PlanEintrag>[]),
      );
}

/// Wochenüberblick: je Tag der Dienst und was ansteht.
class _WeekOverview extends StatelessWidget {
  const _WeekOverview();

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = addDays(today, 6);
    return _PlanFeed(
      builder: (context, plan) => WorkScope(
      builder: (context, work) => StreamBuilder<List<Task>>(
        stream: repo.watchTasks(),
        builder: (context, ts) => StreamBuilder<List<Vehicle>>(
          stream: repo.watchVehicles(),
          builder: (context, vs) => StreamBuilder<List<Horse>>(
            stream: repo.watchHorses(),
            builder: (context, hs) => StreamBuilder<List<HorseDay>>(
              stream: repo.watchHorseDays(_iso(today), _iso(end)),
              builder: (context, hd) => StreamBuilder<List<Booking>>(
                stream: repo.watchAllBookings(),
                builder: (context, bs) => StreamBuilder<List<Termin>>(
                  stream: repo.watchTermine(),
                  builder: (context, tm) {
                  final horses = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
                  final byDay = <String, List<String>>{};
                  void add(String? iso, String text) {
                    if (iso == null) return;
                    byDay.putIfAbsent(iso, () => []).add(text);
                  }

                  final tdays = termineByDay(tm.data ?? const [], Day.fromDateTime(today), Day.fromDateTime(end));
                  for (final e in tdays.entries) {
                    for (final t in e.value) {
                      add(e.key, t.allDay ? t.title : '${terminZeit(t, on: Day.parse(e.key)).split('–').first} ${t.title}');
                    }
                  }
                  for (final t in ts.data ?? const <Task>[]) {
                    if (t.status != 'erledigt') add(t.dueOn, 'Aufgabe: ${t.title}');
                  }
                  for (final v in vs.data ?? const <Vehicle>[]) {
                    add(v.tuvDue, 'TÜV/HU: ${v.name}');
                  }
                  for (final h in hd.data ?? const <HorseDay>[]) {
                    if (!h.deleted) add(h.date, 'Pferd: ${horses[h.horseId] ?? 'Pferd'}');
                  }
                  for (final p in plan) {
                    if (p.date.compareTo(_iso(today)) >= 0 && p.date.compareTo(_iso(end)) <= 0) add(p.date, 'Sport geplant: ${p.text}');
                  }
                  for (final b in bs.data ?? const <Booking>[]) {
                    if (b.date != null && b.source == 'wiederkehrend') {
                      add(b.date, 'Buchung: ${(b.note ?? '').isEmpty ? (b.category ?? '') : b.note} (${b.amount.toStringAsFixed(2)} €)');
                    }
                  }
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (var i = 0; i < 7; i++)
                      Builder(builder: (context) {
                        final day = addDays(today, i);
                        final iso = _iso(day);
                        final d = work.day(day);
                        final holiday = Holidays.nameOf(day);
                        final items = [...?byDay[iso], if (holiday != null) 'Feiertag: $holiday'];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              width: 74,
                              child: Text(
                                  '${const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'][day.weekday - 1]} ${day.day}.${day.month}.',
                                  style: TextStyle(fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.dienst(d.dienst) ?? AppColors.card,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(d.dienst, style: TextStyle(color: AppColors.text, fontSize: 12)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: items.isEmpty
                                  ? const SizedBox.shrink()
                                  : Text(items.join(' · '), style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                            ),
                          ]),
                        );
                      }),
                  ]);
                },
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}
