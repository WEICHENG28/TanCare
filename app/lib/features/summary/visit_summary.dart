import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/timeline_repository.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Days covered by the visit summary (F0.5 AC3).
const int summaryDays = 30;

/// Most photos put in one summary.
const int summaryMaxPhotos = 6;

/// One day's value of a metric.
typedef DayValue = ({DateTime day, double value});

/// Everything the visit summary shows, loaded from the database.
class SummaryData {
  /// Creates the data.
  const new({
    required this.pet,
    required this.from,
    required this.to,
    required this.food,
    required this.feces,
    required this.weight,
    required this.events,
    required this.medications,
    required this.photos,
  });

  /// The pet.
  final Pet pet;

  /// First local day covered.
  final DateTime from;

  /// When the summary was made (UTC).
  final DateTime to;

  /// Food per day (scale3, daily median).
  final List<DayValue> food;

  /// Droppings amount per day (scale3, daily median).
  final List<DayValue> feces;

  /// Weight per day in grams (daily median).
  final List<DayValue> weight;

  /// Alerts, red-flag checks and visits in the period, oldest first.
  final List<TimelineEvent> events;

  /// Prescriptions from visits in the period, with their visit.
  final List<(MedicationRow, ClinicVisitRow)> medications;

  /// Most recent photos in the period, newest first.
  final List<PhotoRow> photos;
}

/// Loads [SummaryData] for [pet] as of [now] (UTC).
Future<SummaryData> loadSummaryData(
  AppDatabase db,
  Pet pet,
  DateTime now,
) async {
  final localNow = now.toLocal();
  final from = DateTime(
    localNow.year,
    localNow.month,
    localNow.day,
  ).subtract(const Duration(days: summaryDays - 1));
  final points = await CheckInRepository(db, _NoClock()).metricPoints(pet.id);
  List<DayValue> daily(String kind, String unit) {
    final byDay = <DateTime, List<double>>{};
    for (final p in points) {
      if (p.metric != kind || p.unit != unit) continue;
      final day = DateTime(
        p.observedAt.year,
        p.observedAt.month,
        p.observedAt.day,
      );
      if (day.isBefore(from) || p.observedAt.isAfter(localNow)) continue;
      (byDay[day] ??= []).add(p.value);
    }
    return [
      for (final MapEntry(key: day, value: values)
          in byDay.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
        (day: day, value: _median(values)),
    ];
  }

  final events = (await TimelineRepository(db).load(pet.id, since: from))
      .where((e) => e is AlertEvent || e is TriageEvent || e is VisitEvent)
      .toList()
      .reversed
      .toList();
  final visits = {
    for (final e in events)
      if (e is VisitEvent) e.row.id: e.row,
  };
  final meds =
      await (db.select(db.medicationRecords)
            ..where((m) => m.visitId.isIn(visits.keys))
            ..orderBy([
              (m) => OrderingTerm.asc(m.visitId),
              (m) => OrderingTerm.asc(m.position),
            ]))
          .get();
  final photos =
      await (db.select(db.photos)
            ..where(
              (p) =>
                  p.petId.equals(pet.id) &
                  p.takenAt.isBiggerOrEqualValue(from.toUtc()),
            )
            ..orderBy([(p) => OrderingTerm.desc(p.takenAt)])
            ..limit(summaryMaxPhotos))
          .get();
  return SummaryData(
    pet: pet,
    from: from,
    to: now.toUtc(),
    food: daily(ObservationKind.food, ObservationUnit.scale3),
    feces: daily(ObservationKind.fecesCount, ObservationUnit.scale3),
    weight: daily(ObservationKind.weight, ObservationUnit.grams),
    events: events,
    medications:
        [
          for (final m in meds)
            if (visits[m.visitId] case final visit?) (m, visit),
        ]..sort((a, b) {
          final byDate = a.$2.visitedAt.compareTo(b.$2.visitedAt);
          if (byDate != 0) return byDate;
          final byVisit = a.$2.id.compareTo(b.$2.id);
          return byVisit != 0
              ? byVisit
              : a.$1.position.compareTo(b.$1.position);
        }),
    photos: photos,
  );
}

/// Builds the visit summary PDF (F0.5 AC3), on the phone (AC4). [font]
/// must cover Chinese (Noto Sans TC).
Future<Uint8List> buildSummaryPdf(
  SummaryData data,
  AppLocalizations l10n,
  ByteData font,
) async {
  await initializeDateFormatting(l10n.localeName);
  final base = pw.Font.ttf(font);
  final theme = pw.ThemeData.withFont(base: base, bold: base);
  // Dates always carry the year: the reader may be a vet months later.
  final dayFormat = DateFormat.yMMMd(l10n.localeName);
  final timeFormat = DateFormat.Hm(l10n.localeName);
  String day(DateTime d) => dayFormat.format(d.toLocal());
  String dayTime(DateTime d) => '${day(d)} ${timeFormat.format(d.toLocal())}';

  final pet = data.pet;
  final doc =
      pw.Document(
        title: l10n.summaryTitle(pet.name),
        creator: 'TanCare',
        theme: theme,
      )..addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(36),
          footer: (context) => pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(l10n.pdfFooter, style: const pw.TextStyle(fontSize: 8)),
              pw.Text(
                '${context.pageNumber} / ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          ),
          build: (context) => [
            pw.Text(
              '${pet.name} ${l10n.pdfHeading}',
              style: const pw.TextStyle(fontSize: 22),
            ),
            pw.SizedBox(height: 4),
            pw.Text(l10n.pdfGenerated(dayTime(data.to))),
            pw.Text(l10n.pdfPeriod(day(data.from), day(data.to))),
            pw.SizedBox(height: 6),
            pw.Text(
              l10n.pdfOwnerRecords,
              style: const pw.TextStyle(color: PdfColors.grey700),
            ),
            _heading(l10n.pdfProfile),
            _profile(l10n, pet, day),
            _heading(l10n.pdfTrends),
            ..._chart(l10n.pdfFood, data.food, data.from, l10n, scale: true),
            ..._chart(l10n.pdfFeces, data.feces, data.from, l10n, scale: true),
            ..._chart(l10n.pdfWeight, data.weight, data.from, l10n),
            _heading(l10n.pdfEvents),
            if (data.events.isEmpty)
              pw.Text(l10n.pdfNoData)
            else
              _events(l10n, data.events, dayTime),
            _heading(l10n.pdfMeds),
            if (data.medications.isEmpty)
              pw.Text(l10n.pdfNoData)
            else
              pw.TableHelper.fromTextArray(
                headers: [
                  l10n.visitDate,
                  l10n.visitMedName,
                  l10n.visitMedInstructions,
                ],
                data: [
                  for (final (med, visit) in data.medications)
                    [
                      day(visit.visitedAt),
                      med.nameAsPrescribed,
                      med.instructionsAsGiven ?? '',
                    ],
                ],
                cellStyle: const pw.TextStyle(fontSize: 10),
                headerStyle: const pw.TextStyle(fontSize: 10),
              ),
            if (data.photos.isNotEmpty) ...[
              _heading(l10n.pdfPhotos),
              pw.Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final photo in data.photos)
                    pw.SizedBox(
                      width: 160,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Image(
                            pw.MemoryImage(photo.bytes),
                            width: 160,
                            height: 160,
                          ),
                          pw.Text(
                            [day(photo.takenAt), ?photo.caption].join(' '),
                            style: const pw.TextStyle(fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
  return await doc.save();
}

pw.Widget _heading(String text) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
  child: pw.Text(text, style: const pw.TextStyle(fontSize: 15)),
);

pw.Widget _profile(
  AppLocalizations l10n,
  Pet pet,
  String Function(DateTime) day,
) {
  final birth = pet.birthDate;
  final rows = <(String, String)>[
    (l10n.pdfSpecies, l10n.species(pet.species)),
    (l10n.pdfBreed, pet.subspeciesOrBreed ?? l10n.pdfNone),
    (l10n.pdfSex, l10n.sex(pet.sex)),
    (l10n.pdfNeutered, l10n.neutered(pet.neutered)),
    (l10n.pdfBirth, birth == null ? l10n.pdfNone : day(birth)),
    (
      l10n.pdfChronic,
      pet.chronicConditions.isEmpty
          ? l10n.pdfNone
          : pet.chronicConditions.join('、'),
    ),
    (l10n.pdfAllergies, pet.allergies ?? l10n.pdfNone),
  ];
  return pw.Table(
    columnWidths: const {0: pw.FixedColumnWidth(90), 1: pw.FlexColumnWidth()},
    children: [
      for (final (label, value) in rows)
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Text(
                label,
                style: const pw.TextStyle(color: PdfColors.grey700),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Text(value),
            ),
          ],
        ),
    ],
  );
}

List<pw.Widget> _chart(
  String title,
  List<DayValue> values,
  DateTime from,
  AppLocalizations l10n, {
  bool scale = false,
}) {
  final header = pw.Padding(
    padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
    child: pw.Text(title, style: const pw.TextStyle(fontSize: 11)),
  );
  if (values.isEmpty) return [header, pw.Text(l10n.pdfNoData)];
  double x(DateTime d) => d.difference(from).inHours / 24;
  final ys = values.map((v) => v.value).toList();
  final List<num> yTicks;
  if (scale) {
    yTicks = [0, 1, 2];
  } else {
    final min = ys.reduce((a, b) => a < b ? a : b);
    final max = ys.reduce((a, b) => a > b ? a : b);
    final step = _niceStep((max - min) / 3);
    final lo = (min / step).floor() * step;
    final hi = (max / step).ceil() * step;
    yTicks = [for (var v = lo; v <= hi + step / 2; v += step) v];
  }
  String dayLabel(num v) {
    final d = from.add(Duration(days: v.round()));
    return '${d.month}/${d.day}';
  }

  return [
    header,
    pw.SizedBox(
      height: 110,
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis(
            const [0, 7, 14, 21, summaryDays - 1],
            format: dayLabel,
            textStyle: const pw.TextStyle(fontSize: 8),
          ),
          yAxis: pw.FixedAxis(
            yTicks,
            format: (v) => v.toStringAsFixed(0),
            textStyle: const pw.TextStyle(fontSize: 8),
            divisions: true,
          ),
        ),
        datasets: [
          pw.LineDataSet(
            data: [
              for (final v in values) pw.PointChartValue(x(v.day), v.value),
            ],
            pointSize: 2,
            color: PdfColors.blueGrey800,
          ),
        ],
      ),
    ),
  ];
}

pw.Widget _events(
  AppLocalizations l10n,
  List<TimelineEvent> events,
  String Function(DateTime) dayTime,
) => pw.TableHelper.fromTextArray(
  cellStyle: const pw.TextStyle(fontSize: 10),
  headerStyle: const pw.TextStyle(fontSize: 10),
  columnWidths: const {0: pw.FixedColumnWidth(130), 1: pw.FlexColumnWidth()},
  headers: const [],
  data: [
    for (final e in events)
      switch (e) {
        AlertEvent(:final row) => [
          dayTime(row.triggeredAt),
          l10n.timelineAlert(_level(l10n, row.level)),
        ],
        TriageEvent(:final row) => [
          dayTime(row.createdAt),
          l10n.timelineTriage(_level(l10n, row.resultLevel)),
        ],
        VisitEvent(:final row) => [
          dayTime(row.visitedAt),
          [
            [l10n.timelineVisit, ?row.clinicName].join('：'),
            if (row.vetName case final v?) '${l10n.visitVet}：$v',
            if (row.reason case final v?) '${l10n.visitReason}：$v',
            if (row.vetExplanation case final v?) '${l10n.visitExplanation}：$v',
            if (row.ownerReportedDiagnosis case final v?)
              '${l10n.pdfVetSaid}：$v',
          ].join('\n'),
        ],
        _ => ['', ''],
      },
  ],
);

String _level(AppLocalizations l10n, String code) => switch (code) {
  'monitor' => l10n.timelineNoRedFlags,
  'unable' => l10n.timelineUnable,
  _ => l10n.level(
    TriageLevel.values.firstWhere(
      (l) => l.name == code,
      orElse: () => TriageLevel.urgent,
    ),
  ),
};

/// A round axis step (1, 2 or 5 times a power of ten) near [raw].
double _niceStep(double raw) {
  if (raw <= 0) return 1;
  var magnitude = 1.0;
  while (magnitude * 10 <= raw) {
    magnitude *= 10;
  }
  while (magnitude > raw) {
    magnitude /= 10;
  }
  for (final f in const [1, 2, 5, 10]) {
    if (f * magnitude >= raw) return (f * magnitude).clamp(1, double.infinity);
  }
  return 10 * magnitude;
}

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// [CheckInRepository.metricPoints] only reads; it needs no clock.
class _NoClock implements IdClock {
  @override
  DateTime now() => throw UnsupportedError('read only');

  @override
  String newId() => throw UnsupportedError('read only');
}
