import 'dart:convert';

import 'package:drift/drift.dart';

import '../logic/finance.dart';
import '../logic/finance_report.dart';
import '../logic/recurring.dart';
import 'closing.dart';
import 'db.dart';
import 'repo.dart';
import 'reiten_repo.dart';

const horseRuleType = 'pferdregel';
const budgetType = 'budget';
const fixType = 'fixkosten';
const oneOffRuleType = 'einmalregel';
const recurringType = 'wiederkehrend';
const sourceRecurring = 'wiederkehrend';
/// Zurückgestellte Regelbuchung (unsichtbar, kommt in ihrem Monat wieder).
const sourceRecurringLater = 'wiederkehrend-spaeter';

/// Eine Zeile der Fixkostenliste.
class FixDef {
  const FixDef(this.id, this.category, this.sub, this.active, this.from, this.to);
  final String id, category, sub;
  final bool active;
  final String? from, to;
}

/// Ausgang einer Sammeländerung von Buchungen.
class BulkResult {
  const BulkResult(this.done, this.closed, this.skipped);

  /// Geändert beziehungsweise gelöscht.
  final int done;

  /// Nicht angefasst, weil vor dem Abschlusstag.
  final int closed;

  /// Nicht angefasst, weil nicht passend (z. B. Transfer bei Umkategorisieren).
  final int skipped;
}

/// Lese- und Schreibzugriffe für den Bereich Finanzen.
extension FinanzenRepo on Repo {
  Stream<List<Booking>> watchAllBookings() => (db.select(db.bookings)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.at)]))
      .watch();

  Future<String> saveBooking({String? id, required BookingsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.bookings).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s),
          source: const Value('app')));
      return nid;
    }
    await (db.update(db.bookings)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  /// Mehrere Buchungen auf einmal löschen. Buchungen vor dem Abschlusstag bleiben unangetastet.
  Future<BulkResult> bulkDeleteBookings(Iterable<String> ids) async {
    final closing = await closingDate();
    final rows = await (db.select(db.bookings)..where((t) => t.id.isIn(ids.toList()) & t.deleted.equals(false))).get();
    var done = 0, closed = 0;
    for (final b in rows) {
      if (closing != null && (b.date ?? '').isNotEmpty && b.date!.compareTo(closing) <= 0) {
        closed++;
        continue;
      }
      await deleteBooking(b.id);
      done++;
    }
    return BulkResult(done, closed, 0);
  }

  /// Mehrere Buchungen auf eine Kategorie (und Unterkategorie) umstellen. Transfers haben keine
  /// Kategorie und werden übersprungen; Buchungen vor dem Abschlusstag bleiben unangetastet.
  Future<BulkResult> bulkRecategorize(Iterable<String> ids, {required String category, String? sub}) async {
    final closing = await closingDate();
    final rows = await (db.select(db.bookings)..where((t) => t.id.isIn(ids.toList()) & t.deleted.equals(false))).get();
    var done = 0, closed = 0, skipped = 0;
    for (final b in rows) {
      if (b.kind == kindTransfer) {
        skipped++;
        continue;
      }
      if (closing != null && (b.date ?? '').isNotEmpty && b.date!.compareTo(closing) <= 0) {
        closed++;
        continue;
      }
      final st = await stamp();
      await (db.update(db.bookings)..where((t) => t.id.equals(b.id))).write(BookingsCompanion(
          category: Value(category),
          subcategory: Value((sub ?? '').isEmpty ? null : sub),
          updatedAt: Value(st),
          updatedBy: Value(deviceId)));
      done++;
    }
    return BulkResult(done, closed, skipped);
  }

  // ------------------------------------------------------------------ Beleg-Fotos

  /// Kennung der Bildzeile eines Belegs (fest, damit Geräte beim Abgleich dieselbe Zeile treffen).
  static String receiptId(String bookingId, int slot) => 'beleg-$bookingId-$slot';

  /// Höchstzahl der Belege je Buchung.
  static const maxReceipts = 3;

  /// Die Belege einer Buchung in ihrer Reihenfolge (JPEG-Bytes).
  Future<List<Uint8List>> receipts(String bookingId) async {
    final rows = await (db.select(db.bookingReceipts)
          ..where((t) => t.bookingId.equals(bookingId) & t.deleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.slot)]))
        .get();
    return [for (final r in rows) if (r.image.isNotEmpty) base64Decode(r.image)];
  }

  /// Buchungen mit mindestens einem Beleg: Kennung → Zahl der Belege (für das Büroklammer-Zeichen).
  Stream<Map<String, int>> watchReceiptCounts() => (db.select(db.bookingReceipts)..where((t) => t.deleted.equals(false)))
      .watch()
      .map((rows) {
        final m = <String, int>{};
        for (final r in rows) {
          if (r.image.isNotEmpty) m[r.bookingId] = (m[r.bookingId] ?? 0) + 1;
        }
        return m;
      });

  /// Speichert die Belege einer Buchung (höchstens [maxReceipts], schon verkleinert). Plätze, die
  /// gleich geblieben sind, werden nicht angefasst; frei gewordene werden als gelöscht markiert,
  /// damit das Entfernen auch beim Abgleich ankommt.
  Future<void> setReceipts(String bookingId, List<Uint8List> jpegs) async {
    if (jpegs.length > maxReceipts) throw ArgumentError('Höchstens $maxReceipts Belege je Buchung.');
    final old = {
      for (final r in await (db.select(db.bookingReceipts)..where((t) => t.bookingId.equals(bookingId))).get()) r.slot: r
    };
    for (var slot = 1; slot <= maxReceipts; slot++) {
      final id = receiptId(bookingId, slot);
      final o = old[slot];
      if (slot <= jpegs.length) {
        final data = base64Encode(jpegs[slot - 1]);
        if (o != null && !o.deleted && o.image == data) continue;
        final s = await stamp();
        if (o == null) {
          await db.into(db.bookingReceipts).insert(BookingReceiptsCompanion.insert(
              id: id, updatedAt: s, updatedBy: deviceId, createdAt: s, bookingId: bookingId, slot: slot, image: data));
        } else {
          await (db.update(db.bookingReceipts)..where((t) => t.id.equals(o.id))).write(BookingReceiptsCompanion(
              image: Value(data), deleted: const Value(false), updatedAt: Value(s), updatedBy: Value(deviceId)));
        }
      } else if (o != null && !o.deleted) {
        final s = await stamp();
        await (db.update(db.bookingReceipts)..where((t) => t.id.equals(o.id))).write(BookingReceiptsCompanion(
            image: const Value(''), deleted: const Value(true), updatedAt: Value(s), updatedBy: Value(deviceId)));
      }
    }
  }

  /// Entfernt alle Belege einer Buchung.
  Future<void> removeReceipts(String bookingId) => setReceipts(bookingId, const []);

  /// Löscht eine Buchung (nur markiert). Ihre Belege bleiben dabei unberührt, damit „Rückgängig“ die
  /// Buchung samt Belegen zurückholen kann; ohne Buchung sind sie nirgends zu sehen.
  Future<void> deleteBooking(String id) => softDelete(db.bookings, id);

  // ------------------------------------------------------------------ Startsalden

  static const _startPrefix = 'startsaldo:';

  Map<String, double> startBalancesOf(Map<String, String> settings) => {
        for (final e in settings.entries)
          if (e.key.startsWith(_startPrefix))
            e.key.substring(_startPrefix.length): double.tryParse(e.value.replaceAll(',', '.')) ?? 0,
      };

  Future<void> setStartBalance(String account, double value) =>
      setSetting('$_startPrefix$account', value.toString());

  // ------------------------------------------------------------------ Konten

  Future<void> setAccountExcluded(String account, bool excluded) =>
      setSetting(FinRules.kExcluded(account), excluded ? '1' : '0');

  /// Die Auswahlzeile des Kontos in der Liste „Konten“; wird bei Bedarf angelegt.
  Future<Choice> ensureAccountChoice(String name) async {
    Future<Choice?> find() => (db.select(db.choices)
          ..where((t) => t.listKey.equals('konto') & t.label.equals(name) & t.deleted.equals(false)))
        .getSingleOrNull();
    var c = await find();
    if (c == null) {
      await addChoice('konto', name);
      c = await find();
    }
    return c!;
  }

  /// Benennt ein Konto um: Buchungen, Vorlagen, Auswahlliste, Startsaldo und Schalter ziehen mit.
  /// Buchungen vor dem Abschlusstag nur mit [includeClosed] (sonst StateError).
  Future<void> renameAccount(String oldName, String newName, {bool includeClosed = false}) async {
    final n = newName.trim();
    if (n.isEmpty || n == oldName) return;
    if (!includeClosed && await accountHasClosedBookings(oldName)) {
      throw StateError('Abschlusstag: Das Konto hat gesperrte Buchungen.');
    }
    final c = await ensureAccountChoice(oldName);
    await updateChoice(c.id, label: n, includeClosed: includeClosed);
  }

  /// Hat das Konto Buchungen, die der Abschlusstag sperrt?
  Future<bool> accountHasClosedBookings(String name) async {
    final c = await closingDate();
    if (c == null) return false;
    final rows = await (db.select(db.bookings)
          ..where((t) =>
              t.deleted.equals(false) & (t.account.equals(name) | t.toAccount.equals(name)) & t.date.isSmallerOrEqualValue(c)))
        .get();
    return rows.isNotEmpty;
  }

  Future<int> bookingsOfAccount(String name) async {
    final rows = await (db.select(db.bookings)
          ..where((t) => t.deleted.equals(false) & (t.account.equals(name) | t.toAccount.equals(name))))
        .get();
    return rows.length;
  }

  /// Löscht ein Konto ohne Buchungen. Gibt false zurück, wenn noch Buchungen daran hängen.
  Future<bool> deleteAccount(String name) async {
    if (await bookingsOfAccount(name) > 0) return false;
    final c = await ensureAccountChoice(name);
    await deleteChoice(c.id);
    await setSetting('startsaldo:$name', '0');
    await setSetting(FinRules.kExcluded(name), '0');
    return true;
  }

  // ------------------------------------------------------------------ Pferd-Zuordnung

  Stream<List<Entry>> watchHorseRules() => watchEntries(horseRuleType);

  Future<void> saveHorseRule({String? id, required String keyword, required String horseId}) =>
      saveEntry(id: id, type: horseRuleType, title: keyword.trim(), data: jsonEncode({'horseId': horseId}));

  /// Ordnet Reiten-Buchungen ohne Pferd anhand der Stichwörter einem Pferd zu.
  /// Gibt die Zahl der zugeordneten Buchungen zurück.
  Future<int> applyHorseRules() => withLockBypass(_applyHorseRules);

  Future<int> _applyHorseRules() async {
    final rules = <(String, String)>[];
    for (final e in await (db.select(db.entries)
          ..where((t) => t.type.equals(horseRuleType) & t.deleted.equals(false)))
        .get()) {
      final h = (jsonDecode(e.data) as Map)['horseId'];
      if (h is String && e.title.trim().isNotEmpty) rules.add((e.title.trim().toLowerCase(), h));
    }
    if (rules.isEmpty) return 0;
    final rows = await (db.select(db.bookings)
          ..where((t) =>
              t.deleted.equals(false) &
              t.horseId.isNull() &
              t.kind.equals(kindExpense) &
              t.category.like('%Reiten%')))
        .get();
    var n = 0;
    for (final b in rows) {
      final hay = '${b.note ?? ''} ${b.description ?? ''}'.toLowerCase();
      final hit = rules.where((r) => hay.contains(r.$1)).firstOrNull;
      if (hit == null) continue;
      final s = await stamp();
      await (db.update(db.bookings)..where((t) => t.id.equals(b.id))).write(
          BookingsCompanion(horseId: Value(hit.$2), updatedAt: Value(s), updatedBy: Value(deviceId)));
      n++;
    }
    return n;
  }

  // ------------------------------------------------------------------ Budget, Fixkosten, einmalige Posten

  Stream<List<Entry>> watchBudgets() => watchEntries(budgetType);
  Stream<List<Entry>> watchFixCosts() => watchEntries(fixType);
  Stream<List<Entry>> watchOneOffRules() => watchEntries(oneOffRuleType);

  /// Aktive Monatsbudgets (ausgeschaltete fehlen hier).
  static Map<String, double> budgetMap(Iterable<Entry> l) => {
        for (final e in l)
          if ((jsonDecode(e.data) as Map)['active'] != false)
            e.title: (jsonDecode(e.data) as Map)['monthly'] is num ? ((jsonDecode(e.data) as Map)['monthly'] as num).toDouble() : 0.0,
      };

  /// Alle Budgets samt Schalter (für den Bearbeiten-Dialog).
  static Map<String, (double, bool)> budgetAll(Iterable<Entry> l) => {
        for (final e in l)
          e.title: (
            (jsonDecode(e.data) as Map)['monthly'] is num ? ((jsonDecode(e.data) as Map)['monthly'] as num).toDouble() : 0.0,
            (jsonDecode(e.data) as Map)['active'] != false
          ),
      };

  /// Aktive Fixkosten als (Kategorie, Unterkategorie); ausgeblendete fehlen hier.
  static List<(String, String)> fixList(Iterable<Entry> l) => [
        for (final e in l)
          if ((jsonDecode(e.data) as Map)['active'] != false) (e.title, ((jsonDecode(e.data) as Map)['sub'] ?? '').toString())
      ];

  /// Zeitraum je aktiver Fixkostenzeile (Schlüssel „Kategorie|Unterkategorie“): von, bis (JJJJ-MM-TT, kann fehlen).
  static Map<String, (String?, String?)> fixLimits(Iterable<Entry> l) {
    final out = <String, (String?, String?)>{};
    for (final e in l) {
      final d = jsonDecode(e.data) as Map;
      if (d['active'] == false) continue;
      final from = (d['from'] ?? '').toString(), to = (d['to'] ?? '').toString();
      if (from.isEmpty && to.isEmpty) continue;
      out['${e.title}|${d['sub'] ?? ''}'] = (from.isEmpty ? null : from, to.isEmpty ? null : to);
    }
    return out;
  }

  static List<FixDef> fixDefs(Iterable<Entry> l) => [
        for (final e in l)
          FixDef(
            e.id,
            e.title,
            ((jsonDecode(e.data) as Map)['sub'] ?? '').toString(),
            (jsonDecode(e.data) as Map)['active'] != false,
            ((jsonDecode(e.data) as Map)['from'] ?? '').toString().isEmpty ? null : (jsonDecode(e.data) as Map)['from'].toString(),
            ((jsonDecode(e.data) as Map)['to'] ?? '').toString().isEmpty ? null : (jsonDecode(e.data) as Map)['to'].toString(),
          )
      ];

  /// Schalter und Zeitraum einer Fixkostenzeile ändern.
  Future<void> updateFix(FixDef d, {bool? active, String? from, String? to}) async {
    final e = await (db.select(db.entries)..where((t) => t.id.equals(d.id))).getSingleOrNull();
    if (e == null) return;
    final m = Map<String, Object?>.from(jsonDecode(e.data) as Map);
    m['active'] = active ?? d.active;
    m['from'] = from ?? '';
    m['to'] = to ?? '';
    await saveEntry(id: d.id, type: fixType, title: d.category, data: jsonEncode(m));
  }

  Future<void> removeFix(String id) => softDelete(db.entries, id);

  /// Monatsbudget einer Kategorie setzen (bei 0 oder leer: entfernen).
  Future<void> setBudget(String category, double? monthly, {bool active = true}) async {
    final ex = await (db.select(db.entries)
          ..where((t) => t.type.equals(budgetType) & t.title.equals(category) & t.deleted.equals(false)))
        .get();
    if (monthly == null || monthly <= 0) {
      for (final e in ex) {
        await softDelete(db.entries, e.id);
      }
      return;
    }
    await saveEntry(id: ex.firstOrNull?.id, type: budgetType, title: category, data: jsonEncode({'monthly': monthly, 'active': active}));
  }

  Future<void> addFixCost(String category, String sub) async {
    final ex = await (db.select(db.entries)..where((t) => t.type.equals(fixType) & t.title.equals(category) & t.deleted.equals(false))).get();
    if (ex.any((e) => ((jsonDecode(e.data) as Map)['sub'] ?? '') == sub)) return;
    await saveEntry(type: fixType, title: category, data: jsonEncode({'sub': sub}));
  }

  Future<void> addOneOffRule(String pattern, double? amount, String remark) async {
    final ex = await (db.select(db.entries)..where((t) => t.type.equals(oneOffRuleType) & t.title.equals(pattern) & t.deleted.equals(false))).get();
    final data = jsonEncode({'amount': amount, 'remark': remark});
    await saveEntry(id: ex.firstOrNull?.id, type: oneOffRuleType, title: pattern, data: data);
  }

  /// Markiert Buchungen als einmalig, wenn eine Regel passt. Entfernt nie eine Markierung.
  Future<int> applyOneOffRules() => withLockBypass(_applyOneOffRules);

  Future<int> _applyOneOffRules() async {
    final rules = <(String, double?)>[];
    for (final e in await (db.select(db.entries)..where((t) => t.type.equals(oneOffRuleType) & t.deleted.equals(false))).get()) {
      final a = (jsonDecode(e.data) as Map)['amount'];
      rules.add((e.title, a is num ? a.toDouble() : null));
    }
    if (rules.isEmpty) return 0;
    final rows = await (db.select(db.bookings)
          ..where((t) => t.deleted.equals(false) & t.oneOff.equals(false) & t.note.isNotNull()))
        .get();
    var n = 0;
    for (final b in rows) {
      if (!rules.any((r) => matchesOneOff(b.note, b.amount, r.$1, r.$2))) continue;
      final s = await stamp();
      await (db.update(db.bookings)..where((t) => t.id.equals(b.id)))
          .write(BookingsCompanion(oneOff: const Value(true), updatedAt: Value(s), updatedBy: Value(deviceId)));
      n++;
    }
    return n;
  }

  // ------------------------------------------------------------------ Wiederkehrende Buchungen

  Stream<List<Entry>> watchRecurring() => watchEntries(recurringType);

  /// Legt eine Vorlage an oder ändert sie. Noch offene künftige Buchungen der Vorlage werden
  /// neu erzeugt; Vergangenes bleibt unverändert.
  Future<void> saveRecurring({String? id, required String name, required Map<String, Object?> data, DateTime? now}) async {
    var ver = 1;
    if (id != null) {
      final old = await (db.select(db.entries)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (old != null) ver = (((jsonDecode(old.data) as Map)['ver'] as num?)?.toInt() ?? 1) + 1;
    }
    await saveEntry(id: id, type: recurringType, title: name, data: jsonEncode({...data, 'ver': ver}));
    await generateRecurring(now: now);
  }

  Future<void> deleteRecurring(String id, {DateTime? now}) async {
    await softDelete(db.entries, id);
    // Nur unveränderte künftige Buchungen verschwinden; was Sie bearbeitet haben, bleibt.
    final today = isoOf(now ?? DateTime.now());
    final rows = await (db.select(db.bookings)
          ..where((t) => t.deleted.equals(false) & t.source.equals(sourceRecurring) & t.id.like('rec:$id:%') & t.date.isBiggerThanValue(today)))
        .get();
    for (final b in rows) {
      if (!recEdited(b)) await deleteBooking(b.id);
    }
  }

  static String recBookingId(String tpl, int ver, String date) => 'rec:$tpl:$ver:$date';

  /// Der Regeltermin einer wiederkehrenden Buchung (JJJJ-MM-TT) oder null.
  static String? recRuleDate(Booking b) {
    if (b.source != sourceRecurring || !b.id.startsWith('rec:')) return null;
    return b.id.substring(b.id.lastIndexOf(':') + 1);
  }

  /// Von Hand angefasst (anderes Datum, Betrag usw.)? Solche Buchungen löscht und ersetzt die App nie.
  static bool recEdited(Booking b) => b.updatedAt != b.createdAt || (recRuleDate(b) != null && b.date != recRuleDate(b));

  /// Erzeugt die Buchungen aller Vorlagen für den laufenden Monat (ab dem Ersten, als „geplant“,
  /// solange der Tag nach heute liegt). Regeln:
  ///  - Ein Regeltermin entsteht nur einmal, auch wenn Sie die Buchung verschoben, geändert,
  ///    gelöscht oder die Vorlage später geändert haben.
  ///  - Unveränderte Buchungen späterer Monate (aus älteren Versionen) werden zurückgestellt und
  ///    kommen in ihrem Monat wieder.
  ///  - Bearbeitete Buchungen bleiben immer unangetastet.
  Future<int> generateRecurring({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final todayIso = isoOf(today);
    final from = DateTime(today.year, today.month, 1);
    final to = DateTime(today.year, today.month + 1, 0);
    final toIso = isoOf(to);
    var n = 0;
    final closing = await closingDate();
    final tpls = await (db.select(db.entries)..where((t) => t.type.equals(recurringType) & t.deleted.equals(false))).get();
    for (final t in tpls) {
      final d = jsonDecode(t.data) as Map;
      final ver = (d['ver'] as num?)?.toInt() ?? 1;
      final skip = {for (final x in (d['skip'] as List?) ?? const []) x.toString()};
      // Aufräumen: unveränderte Buchungen späterer Monate oder alter Fassungen der Vorlage zurückstellen.
      final live = await (db.select(db.bookings)
            ..where((x) => x.deleted.equals(false) & x.source.equals(sourceRecurring) & x.id.like('rec:${t.id}:%')))
          .get();
      for (final b in live) {
        if (recEdited(b)) continue;
        final rule = recRuleDate(b)!;
        if (skip.contains(rule)) {
          await _deferBooking(b.id); // ausgelassener Termin: unveränderte Buchung verschwindet
          continue;
        }
        final oldVer = !b.id.startsWith('rec:${t.id}:$ver:');
        if (rule.compareTo(toIso) > 0 || (oldVer && rule.compareTo(todayIso) > 0)) await _deferBooking(b.id);
      }
      final start = DateTime.tryParse((d['start'] ?? '').toString());
      if (start == null) continue;
      final every = RecEvery.values.firstWhere((e) => e.name == d['every'], orElse: () => RecEvery.monthly);
      final amount = (d['amount'] as num?)?.toDouble();
      if (amount == null) continue;
      final dates = recOccurrences(
        start: start,
        end: DateTime.tryParse((d['end'] ?? '').toString()),
        every: every,
        weeks: (d['weeks'] as num?)?.toInt() ?? 1,
        from: from,
        to: to,
      );
      for (final day in dates) {
        final iso = isoOf(day);
        if (skip.contains(iso)) continue;
        if (closing != null && iso.compareTo(closing) <= 0) continue;
        // Gibt es diesen Regeltermin schon (jede Fassung, auch gelöscht oder verschoben)? Dann nichts tun.
        final same = await (db.select(db.bookings)..where((x) => x.id.like('rec:${t.id}:%:$iso'))).get();
        if (same.any((x) => x.source != sourceRecurringLater)) continue;
        final bid = recBookingId(t.id, ver, iso);
        final s = await stamp();
        final note = (d['note'] as String?)?.isNotEmpty == true ? d['note'] as String : t.title;
        if (same.any((x) => x.id == bid)) {
          // Zurückgestellte Buchung derselben Fassung: wieder einsetzen.
          await (db.update(db.bookings)..where((x) => x.id.equals(bid))).write(BookingsCompanion(
            updatedAt: Value(s), createdAt: Value(s), updatedBy: Value(deviceId), deleted: const Value(false),
            source: const Value(sourceRecurring), year: Value(day.year), amount: Value(amount), date: Value(iso),
            account: Value(d['account'] as String?), toAccount: Value(d['toAccount'] as String?),
            category: Value(d['category'] as String?), subcategory: Value(d['sub'] as String?),
            note: Value(note), kind: Value((d['kind'] ?? kindExpense).toString()),
          ));
          n++;
          continue;
        }
        await db.into(db.bookings).insert(BookingsCompanion.insert(
              id: bid, updatedAt: s, updatedBy: deviceId, createdAt: s,
              year: day.year, amount: amount,
              date: Value(iso),
              account: Value(d['account'] as String?),
              toAccount: Value(d['toAccount'] as String?),
              category: Value(d['category'] as String?),
              subcategory: Value(d['sub'] as String?),
              note: Value(note),
              kind: Value((d['kind'] ?? kindExpense).toString()),
              source: const Value(sourceRecurring),
            ));
        n++;
      }
    }
    return n;
  }

  /// Nimmt eine unveränderte Regelbuchung aus der Liste, ohne dass der Termin als „gelöscht von Hand“ gilt.
  Future<void> _deferBooking(String id) async {
    final s = await stamp();
    await (db.update(db.bookings)..where((t) => t.id.equals(id))).write(BookingsCompanion(
        deleted: const Value(true), source: const Value(sourceRecurringLater), updatedAt: Value(s), updatedBy: Value(deviceId)));
  }
}
