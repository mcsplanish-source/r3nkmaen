// Neutrale Beschreibung einer Auswertung; daraus entstehen PDF und Excel-Datei.

class ReportTable {
  const ReportTable({
    required this.columns,
    required this.rows,
    this.fills,
    this.rightAligned = const {},
    this.widths,
    this.boldLast = false,
    this.dense = false,
  });
  final List<String> columns;
  final List<List<String>> rows;

  /// Hintergrundfarbe je Zelle (ARGB, z. B. 0xFFFFF2B8) oder null.
  final List<List<int?>>? fills;

  /// Spalten, die rechtsbündig stehen.
  final Set<int> rightAligned;

  /// Relative Spaltenbreiten (Standard: gleich breit).
  final List<double>? widths;
  final bool boldLast;

  /// Sehr kleine Schrift für breite Tabellen (Jahresübersicht).
  final bool dense;
}

class ReportBlock {
  const ReportBlock({this.heading, this.table, this.lines = const []});
  final String? heading;
  final ReportTable? table;
  final List<String> lines;
}

class ReportDoc {
  const ReportDoc({
    required this.title,
    required this.fileBase,
    required this.blocks,
    this.subtitle,
    this.landscape = false,
  });
  final String title;
  final String? subtitle;
  final String fileBase; // Dateiname ohne Endung
  final bool landscape;
  final List<ReportBlock> blocks;
}
