import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:tancare/data/database.dart';

/// Thrown when the database cannot be opened safely. The app must show an
/// error instead of falling back to an unencrypted database (S8).
class DatabaseOpenException implements Exception {
  /// Creates the exception.
  const new(this.message);

  /// What went wrong (not shown to the user verbatim).
  final String message;

  @override
  String toString() => 'DatabaseOpenException: $message';
}

/// Where the database key lives.
abstract interface class DatabaseKeyStore {
  /// The stored key, or `null` when there is none yet.
  Future<String?> read();

  /// Stores [key].
  Future<void> write(String key);
}

/// Key store backed by the platform keychain/keystore (PRIVACY section 3).
class SecureDatabaseKeyStore implements DatabaseKeyStore {
  /// Creates the store.
  const new([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _name = 'tancare.db.key.v1';

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
}

/// A new random 256-bit key as 64 hex characters.
String generateDatabaseKey([Random? random]) {
  final rng = random ?? Random.secure();
  return List.generate(
    32,
    (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Returns the stored key, creating and storing one on first use.
Future<String> loadOrCreateKey(DatabaseKeyStore store) async {
  final existing = await store.read();
  if (existing != null) {
    if (!_hexKey.hasMatch(existing)) {
      throw const DatabaseOpenException('stored key has an unexpected format');
    }
    return existing;
  }
  final key = generateDatabaseKey();
  await store.write(key);
  return key;
}

final _hexKey = RegExp(r'^[0-9a-f]{64}$');

/// Applies [hexKey] to a freshly opened SQLCipher connection and verifies
/// that SQLCipher is really in use and the key is right.
///
/// Throws [DatabaseOpenException] otherwise, so the app never silently
/// writes plaintext (the sqlite3 package warns that Dart can fall back to
/// the system SQLite when native assets fail to load).
void applyKey(Database db, String hexKey) {
  if (!_hexKey.hasMatch(hexKey)) {
    throw const DatabaseOpenException('key must be 64 lowercase hex chars');
  }
  final cipher = db.select('PRAGMA cipher_version');
  if (cipher.isEmpty || (cipher.first.values.first as String?) == null) {
    throw const DatabaseOpenException('SQLCipher is not available');
  }
  // A raw key in blob-literal form skips SQLCipher's passphrase KDF.
  db.execute("PRAGMA key = \"x'$hexKey'\"");
  try {
    // Fails with "file is not a database" when the key is wrong.
    db.select('SELECT count(*) FROM sqlite_master');
  } on SqliteException catch (e) {
    throw DatabaseOpenException('cannot read database: ${e.message}');
  }
}

/// Opens the encrypted database file at [file] with [hexKey].
AppDatabase openEncryptedDatabase(File file, String hexKey) =>
    AppDatabase(NativeDatabase(file, setup: (db) => applyKey(db, hexKey)));

/// The database file inside the app's private support directory.
Future<File> defaultDatabaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'tancare.sqlite'));
}

/// Opens the app database with its key from the platform key store.
Future<AppDatabase> openAppDatabase({
  DatabaseKeyStore keyStore = const SecureDatabaseKeyStore(),
}) async {
  final key = await loadOrCreateKey(keyStore);
  final db = openEncryptedDatabase(await defaultDatabaseFile(), key);
  // Drift opens lazily; force it so key problems surface at startup.
  await db.customSelect('SELECT 1').get();
  return db;
}
