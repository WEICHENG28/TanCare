import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DataClass, ValueSerializer;
import 'package:path/path.dart' as p;
import 'package:tancare/data/database.dart';

/// Format version of the export archive. Bump it when the layout changes.
const int exportFormatVersion = 1;

/// Builds the "export all data" archive (F0.8 AC1): `data.json` with every
/// table, plus a `photos/` folder. Photos arrive with later milestones;
/// [photoDir] is copied as-is when it exists.
class ExportService {
  /// Creates the service.
  const new(this._db, {this.photoDir});

  final AppDatabase _db;

  /// Folder holding the app's photo files, if any.
  final Directory? photoDir;

  /// The archive bytes, exported at [now].
  Future<Uint8List> buildArchive(DateTime now) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _db.allTables) {
      final rows = await _db.select(table).get();
      tables[table.actualTableName] = [
        for (final row in rows)
          if (row is DataClass) row.toJson(serializer: _serializer),
      ];
    }
    final data = {
      'format': 'tancare-export',
      'format_version': exportFormatVersion,
      'schema_version': _db.schemaVersion,
      'exported_at': now.toUtc().toIso8601String(),
      'tables': tables,
    };
    final archive = Archive()
      ..addFile(
        ArchiveFile.bytes(
          'data.json',
          utf8.encode(const JsonEncoder.withIndent('  ').convert(data)),
        ),
      );
    final photos = photoDir;
    if (photos != null && photos.existsSync()) {
      for (final file in photos.listSync(recursive: true).whereType<File>()) {
        final name = p.posix.joinAll([
          'photos',
          ...p.split(p.relative(file.path, from: photos.path)),
        ]);
        archive.addFile(ArchiveFile.bytes(name, file.readAsBytesSync()));
      }
    }
    return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
  }

  /// Writes the archive into [dir] and returns the file.
  Future<File> writeArchive(Directory dir, DateTime now) async {
    final stamp = now
        .toUtc()
        .toIso8601String()
        .replaceAll(RegExp('[-:]'), '')
        .split('.')
        .first;
    final file = File(p.join(dir.path, 'tancare-export-$stamp.zip'));
    await file.writeAsBytes(await buildArchive(now), flush: true);
    return file;
  }
}

const _serializer = ValueSerializer.defaults(
  serializeDateTimeValuesAsString: true,
);
