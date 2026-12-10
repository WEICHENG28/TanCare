import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DataClass, ValueSerializer;
import 'package:path/path.dart' as p;
import 'package:tancare/data/database.dart';

/// Format version of the export archive. Bump it when the layout changes.
/// 2: photo bytes moved out of `data.json` into `photos/<id>.<ext>`.
const int exportFormatVersion = 2;

/// Builds the "export all data" archive (F0.8 AC1): `data.json` with every
/// table, plus a `photos/` folder. Photos are stored in the encrypted
/// database; each row in `data.json` names its file instead of holding the
/// bytes.
class ExportService {
  /// Creates the service.
  const new(this._db);

  final AppDatabase _db;

  /// The archive bytes, exported at [now].
  Future<Uint8List> buildArchive(DateTime now) async {
    final tables = <String, List<Map<String, Object?>>>{};
    final photoFiles = <String, Uint8List>{};
    for (final table in _db.allTables) {
      final rows = await _db.select(table).get();
      tables[table.actualTableName] = [
        for (final row in rows)
          if (row is PhotoRow)
            _photoJson(row, photoFiles)
          else if (row is DataClass)
            row.toJson(serializer: _serializer),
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
    for (final MapEntry(key: name, value: bytes) in photoFiles.entries) {
      archive.addFile(ArchiveFile.bytes(name, bytes));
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

Map<String, Object?> _photoJson(PhotoRow row, Map<String, Uint8List> files) {
  final ext = row.mimeType == 'image/png' ? 'png' : 'jpg';
  final name = 'photos/${row.id}.$ext';
  files[name] = row.bytes;
  return row.toJson(serializer: _serializer)
    ..remove('bytes')
    ..['file'] = name;
}
