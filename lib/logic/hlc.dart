/// Hybride logische Uhr für den Geräteabgleich.
///
/// Jede Änderung bekommt einen Zeitstempel (Millisekunden + Zähler in einer
/// Zahl). Er wächst auf einem Gerät immer weiter, auch wenn die Uhr falsch
/// geht oder zurückgestellt wird. Beim Abgleich übernimmt das Gerät den
/// größten gesehenen Wert, so kann eine spätere Änderung nie einen kleineren
/// Zeitstempel bekommen als eine bereits gesehene.
class HybridClock {
  HybridClock({this._last = 0, int Function()? nowMs})
      : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  int _last;
  final int Function() _nowMs;

  static const int _counterBits = 16;
  static const int _counterMask = (1 << _counterBits) - 1;

  int get last => _last;

  static int pack(int ms, int counter) => (ms << _counterBits) | counter;
  static int physicalOf(int stamp) => stamp >> _counterBits;
  static int counterOf(int stamp) => stamp & _counterMask;

  /// Nächster Zeitstempel für eine lokale Änderung.
  int next() {
    final nowStamp = pack(_nowMs(), 0);
    _last = nowStamp > _last ? nowStamp : _last + 1;
    return _last;
  }

  /// Beim Abgleich: größten gesehenen Zeitstempel übernehmen.
  void observe(int remoteStamp) {
    if (remoteStamp > _last) _last = remoteStamp;
  }

  static DateTime toDateTime(int stamp) =>
      DateTime.fromMillisecondsSinceEpoch(physicalOf(stamp));
}
