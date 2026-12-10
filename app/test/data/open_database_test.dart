import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/open_database.dart';

class MemoryKeyStore implements DatabaseKeyStore {
  String? key;
  int writes = 0;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String value) async {
    key = value;
    writes++;
  }
}

PetsCompanion pet(String id) {
  final now = DateTime.utc(2026, 12, 10);
  return PetsCompanion.insert(
    id: id,
    name: '黑炭',
    species: 'hamster',
    createdAt: now,
    updatedAt: now,
    subspeciesOrBreed: const Value('syrian'),
  );
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('tancare_db_'));
  tearDown(() => dir.deleteSync(recursive: true));

  final keyA = generateDatabaseKey(Random(1));
  final keyB = generateDatabaseKey(Random(2));

  test('SQLCipher is the linked SQLite build', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    final version = db.select('PRAGMA cipher_version');
    expect(version, isNotEmpty);
    expect(version.first.values.first, isA<String>());
  });

  test('data round-trips with the right key', () async {
    final file = File('${dir.path}/a.sqlite');
    final db = openEncryptedDatabase(file, keyA);
    await db.into(db.pets).insert(pet('p1'));
    await db.close();

    final again = openEncryptedDatabase(file, keyA);
    expect((await again.select(again.pets).get()).single.name, '黑炭');
    await again.close();
  });

  test('the file on disk is not plaintext and needs the key', () async {
    final file = File('${dir.path}/b.sqlite');
    final db = openEncryptedDatabase(file, keyA);
    await db.into(db.pets).insert(pet('p1'));
    await db.close();

    final bytes = file.readAsBytesSync();
    expect(String.fromCharCodes(bytes.take(16)), isNot('SQLite format 3\x00'));

    final wrong = openEncryptedDatabase(file, keyB);
    await expectLater(
      wrong.select(wrong.pets).get(),
      throwsA(isA<DatabaseOpenException>()),
    );
    await wrong.close();

    final plain = AppDatabase(NativeDatabase(file));
    await expectLater(plain.select(plain.pets).get(), throwsA(anything));
    await plain.close();
  });

  test('applyKey rejects a malformed key before touching the file', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    expect(
      () => applyKey(db, 'not-hex'),
      throwsA(isA<DatabaseOpenException>()),
    );
  });

  test('loadOrCreateKey creates once, then reuses', () async {
    final store = MemoryKeyStore();
    final first = await loadOrCreateKey(store);
    final second = await loadOrCreateKey(store);
    expect(first, second);
    expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(store.writes, 1);
  });

  test('loadOrCreateKey refuses a corrupted stored key', () async {
    final store = MemoryKeyStore()..key = 'abc';
    await expectLater(
      loadOrCreateKey(store),
      throwsA(isA<DatabaseOpenException>()),
    );
  });

  test('generated keys differ and are 64 hex chars', () {
    expect(keyA, isNot(keyB));
    expect(generateDatabaseKey(), hasLength(64));
    expect(
      const DatabaseOpenException('x').toString(),
      'DatabaseOpenException: x',
    );
  });
}
