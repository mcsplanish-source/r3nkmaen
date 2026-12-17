import 'dart:async';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/backup.dart';
import 'data/closing.dart';
import 'data/db.dart';
import 'data/finance_repo.dart';
import 'data/haushalt_repo.dart';
import 'data/kalender_repo.dart';
import 'data/paths.dart';
import 'data/protection.dart';
import 'data/repo.dart';
import 'data/vault.dart';
import 'data/work_repo.dart';
import 'data/write_guard.dart';
import 'features/erinnerung_dialog.dart';
import 'features/lock_screen.dart';
import 'logic/holidays.dart';
import 'logic/pc_erinnerung.dart';
import 'logic/phone_sync.dart';
import 'ui/services.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE');
  final location = await DataLocation.find();
  final dbFile = File(p.join(location.directory.path, 'eigene_app.sqlite'));
  // Eine vorgemerkte Wiederherstellung wird VOR dem Öffnen eingespielt.
  await BackupService.applyPendingRestore(dbFile);
  final protection = await Protection.load(location.directory, vault: DeviceVault());
  final mode = await _savedTheme();
  final figuren = await _savedFiguren();
  final rund = await _savedRund();
  final schrift = await _savedSchrift();
  runApp(Bootstrap(
      dbFile: dbFile, portable: location.portable, protection: protection, themeMode: mode, figuren: figuren, rund: rund, schrift: schrift));
}

/// Das Farbschema wird auch außerhalb der Datenbank gemerkt, damit der
/// Sperrbildschirm schon im richtigen Schema erscheint.
Future<String?> _savedTheme() async {
  try {
    return (await SharedPreferences.getInstance()).getString('theme');
  } catch (_) {
    return null;
  }
}

/// Auch „Figuren zeigen“ wird außerhalb der Datenbank gemerkt (Sperrbildschirm); Vorgabe: an.
Future<bool> _savedFiguren() async {
  try {
    return (await SharedPreferences.getInstance()).getString('figuren') != '0';
  } catch (_) {
    return true;
  }
}

/// Die Form (Klassisch oder Rund) wird ebenfalls außerhalb der Datenbank gemerkt; Vorgabe: Klassisch.
Future<bool> _savedRund() async {
  try {
    return (await SharedPreferences.getInstance()).getString('form') == 'rund';
  } catch (_) {
    return false;
  }
}

/// Die Schriftgröße wird ebenfalls außerhalb der Datenbank gemerkt (Sperrbildschirm); Vorgabe: Normal.
Future<double> _savedSchrift() async {
  try {
    return AppStil.schriftStufe(double.tryParse((await SharedPreferences.getInstance()).getString('schrift') ?? ''));
  } catch (_) {
    return 1.0;
  }
}

/// Startet das Programm: bei eingerichtetem Passwort zuerst der Sperrbildschirm,
/// dann wird die (verschlüsselte) Datenbank geöffnet.
class Bootstrap extends StatefulWidget {
  const Bootstrap({
    super.key,
    required this.dbFile,
    required this.protection,
    this.portable = false,
    this.themeMode,
    this.figuren = true,
    this.rund = false,
    this.schrift = 1.0,
  });
  final File dbFile;
  final Protection protection;
  final bool portable;
  final String? themeMode;
  final bool figuren;
  final bool rund;
  final double schrift;

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  Widget? app;
  Object? failure;

  Protection get prot => widget.protection;

  @override
  void initState() {
    super.initState();
    final mode = widget.themeMode ?? 'standard';
    AppStil.figuren = widget.figuren;
    AppStil.rund = widget.rund;
    AppStil.schrift = widget.schrift;
    final sys = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    AppColors.use(mode == ThemeController.systemId
        ? (sys == Brightness.dark ? Palette.dunkel : Palette.standard)
        : Palette.byId(mode));
    if (prot.enabled) {
      prot.addListener(_unlockedChanged);
    } else {
      _open();
    }
  }

  void _unlockedChanged() {
    if (prot.unlocked && app == null && failure == null) {
      prot.removeListener(_unlockedChanged);
      _open();
    }
  }

  @override
  void dispose() {
    prot.removeListener(_unlockedChanged);
    super.dispose();
  }

  Future<void> _open() async {
    try {
      // Steht ein Datenbank-Update an, zuerst sichern; ohne Sicherung kein Update.
      await BackupService.beforeSchemaUpgrade(widget.dbFile, key: prot.masterKey, target: AppDatabase.currentSchema);
      final db = AppDatabase.file(widget.dbFile, key: prot.masterKey);
      final repo = await Repo.open(db);
      final backup = BackupService(db, widget.dbFile, keyProvider: () => prot.masterKey);
      await backup.autoDaily();
      await repo.applyWriteProtect();
      if (!writeProtected.value) {
        try {
          await repo.generateRecurring();
        } catch (_) {}
      }
      final mode = await repo.localValue('theme') ?? widget.themeMode ?? 'standard';
      final figuren = (await repo.localValue('figuren') ?? (widget.figuren ? '1' : '0')) != '0';
      final rund = (await repo.localValue('form') ?? (widget.rund ? 'rund' : 'klassisch')) == 'rund';
      final schrift = AppStil.schriftStufe(double.tryParse(await repo.localValue('schrift') ?? '') ?? widget.schrift);
      if (!mounted) return;
      setState(() => app = EigeneApp(
            repo: repo,
            backup: backup,
            portable: widget.portable,
            initialTheme: mode,
            initialFiguren: figuren,
            initialRund: rund,
            initialSchrift: schrift,
            protection: prot,
            dbFile: widget.dbFile,
          ));
    } catch (e) {
      if (mounted) setState(() => failure = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (app != null) return app!;
    return MaterialApp(
      title: 'R3nkMän',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('de', 'DE'),
      supportedLocales: const [Locale('de', 'DE')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => AppStil.mitSchrift(context, child!),
      home: failure != null
          ? Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Die Datenbank konnte nicht geöffnet werden.\n\n$failure', textAlign: TextAlign.center),
                ),
              ),
            )
          : prot.enabled && !prot.unlocked
              ? LockScreen(protection: prot, dbFile: widget.dbFile)
              : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

class EigeneApp extends StatefulWidget {
  const EigeneApp({
    super.key,
    required this.repo,
    required this.backup,
    this.portable = false,
    this.initialTheme = 'standard',
    this.initialFiguren = true,
    this.initialRund = false,
    this.initialSchrift = 1.0,
    this.protection,
    this.dbFile,
  });
  final bool portable;
  final Repo repo;
  final BackupService backup;
  final String initialTheme;
  final bool initialFiguren;
  final bool initialRund;
  final double initialSchrift;
  final Protection? protection;
  final File? dbFile;

  @override
  State<EigeneApp> createState() => _EigeneAppState();
}

final messengerKey = GlobalKey<ScaffoldMessengerState>();
final navigatorKey = GlobalKey<NavigatorState>();

class _EigeneAppState extends State<EigeneApp> with WidgetsBindingObserver {
  late final ThemeController theme;
  StreamSubscription<List<Entry>>? _holidaySub;
  final _phoneSubs = <StreamSubscription<Object?>>[];
  Timer? _phoneTimer;
  late final PhoneSync _phone = PhoneSync(widget.repo);
  late final PcErinnerung _pc = PcErinnerung(_phone);
  Timer? _pcTimer;
  bool _pcLaeuft = false;
  int version = 0;

  @override
  void initState() {
    super.initState();
    Shell.lastIndex = 0;
    theme = ThemeController(
      mode: widget.initialTheme,
      figuren: widget.initialFiguren,
      rund: widget.initialRund,
      schrift: widget.initialSchrift,
      systemBrightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
    )..addListener(_changed);
    WidgetsBinding.instance.addObserver(this);
    // Feiertage (einstellbar unter Arbeit) gelten in allen Kalendern.
    widget.repo.ensureWorkDefaults().catchError((_) {});
    _holidaySub = widget.repo.watchWorkEntries().listen((es) {
      Holidays.calendar = buildWorkConfig(es).holidays;
    }, onError: (_) {});
    _startPhoneSync();
    _startPcErinnerungen();
    PlatformDispatcher.instance.onError = (error, stack) {
      if (isClosingError(error)) {
        messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
              content: Text('Gesperrt: Vor dem Abschlusstag lässt sich nichts ändern. Der Abschlusstag steht unter Einstellungen.')));
        return true;
      }
      if (isWriteProtectError(error)) {
        messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Schreibschutz ist an: Änderungen sind gesperrt. Aufheben unter Einstellungen.')));
        return true;
      }
      return false;
    };
  }

  /// Erinnerungen und Widget (nur Android): bei Änderungen der Daten und beim Zurückkehren in die App abgleichen.
  void _startPhoneSync() {
    if (!_phone.bridge.available) return;
    final r = widget.repo;
    for (final s in <Stream<Object?>>[r.watchTermine(), r.watchTasks(), r.watchVehicles(), r.watchWorkEntries(), r.watchWorkDays()]) {
      _phoneSubs.add(s.listen((_) => _phoneSoon(), onError: (_) {}));
    }
  }

  /// Erinnerungen am PC: alle 30 Sekunden prüfen, ob etwas fällig ist, solange die App läuft.
  void _startPcErinnerungen() {
    if (!_phone.bridge.desktop) return;
    _pcTimer = Timer.periodic(const Duration(seconds: 30), (_) => _pcPruefen());
    Timer(const Duration(seconds: 3), _pcPruefen);
  }

  Future<void> _pcPruefen() async {
    if (_pcLaeuft || !mounted) return;
    final prot = widget.protection;
    if (prot != null && prot.enabled && !prot.unlocked) return; // gesperrt: nichts anzeigen
    _pcLaeuft = true;
    try {
      final liste = await _pc.faellig();
      final ctx = navigatorKey.currentContext;
      if (liste.isNotEmpty && ctx != null && ctx.mounted) {
        final spaeter = await zeigeErinnerungen(ctx, liste);
        if (spaeter != null) _pc.schlummern(liste, dauer: spaeter);
      }
    } catch (_) {
    } finally {
      _pcLaeuft = false;
    }
  }

  void _phoneSoon() {
    _phoneTimer?.cancel();
    _phoneTimer = Timer(const Duration(seconds: 4), () async {
      try {
        await _phone.run();
      } catch (_) {}
    });
  }

  Future<void> _changed() async {
    try {
      await Future.wait([
        widget.repo.setLocalValue('theme', theme.mode),
        widget.repo.setLocalValue('figuren', theme.figuren ? '1' : '0'),
        widget.repo.setLocalValue('form', theme.rund ? 'rund' : 'klassisch'),
        widget.repo.setLocalValue('schrift', '${theme.schrift}'),
      ]);
    } catch (_) {}
    if (!mounted) return;
    setState(() => version++);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('theme', theme.mode);
      await prefs.setString('figuren', theme.figuren ? '1' : '0');
      await prefs.setString('form', theme.rund ? 'rund' : 'klassisch');
      await prefs.setString('schrift', '${theme.schrift}');
    } catch (_) {}
  }

  @override
  void didChangePlatformBrightness() {
    theme.setSystemBrightness(WidgetsBinding.instance.platformDispatcher.platformBrightness);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.protection?.lifecycle(state);
    if (state == AppLifecycleState.resumed) {
      if (_phone.bridge.available) _phoneSoon();
      if (_phone.bridge.desktop) _pcPruefen();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _holidaySub?.cancel();
    _phoneTimer?.cancel();
    _pcTimer?.cancel();
    for (final s in _phoneSubs) {
      s.cancel();
    }
    theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prot = widget.protection;
    return Services(
      repo: widget.repo,
      backup: widget.backup,
      portable: widget.portable,
      theme: theme,
      protection: prot,
      child: MaterialApp(
        key: ValueKey('${theme.palette.id}$version'),
        title: 'R3nkMän',
        scaffoldMessengerKey: messengerKey,
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('de', 'DE'),
        supportedLocales: const [Locale('de', 'DE')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => AppStil.mitSchrift(
            context, prot == null ? child! : LockGate(protection: prot, dbFile: widget.dbFile, child: child!)),
        home: const Shell(),
      ),
    );
  }
}
