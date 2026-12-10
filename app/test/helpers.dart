import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/app.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/settings/settings_page.dart';

/// Fixed clock with sequential, time-ordered IDs.
class FakeIdClock implements IdClock {
  new([DateTime? start]) : time = start ?? DateTime.utc(2026, 12, 10, 9);

  DateTime time;
  int _next = 0;

  @override
  DateTime now() => time;

  @override
  String newId() => 'id-${(_next++).toString().padLeft(4, '0')}';
}

/// An in-memory database whose streams close synchronously in tests.
AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Records files handed to the share sheet.
class ShareRecorder {
  final List<File> files = [];

  Future<void> call(File file) async => files.add(file);
}

/// Pumps the whole app on an in-memory database.
Future<void> pumpTanCare(
  WidgetTester tester, {
  required AppDatabase db,
  FakeIdClock? clock,
  String initialLocation = '/',
  List<Locale> deviceLocales = const [Locale('zh', 'TW')],
  Directory? exportDir,
  ShareRecorder? share,
  double textScale = 1,
}) async {
  // A tall phone-sized screen so whole pages are built.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = deviceLocales;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final dir = exportDir ?? Directory.systemTemp.createTempSync('tancare_x_');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        idClockProvider.overrideWithValue(clock ?? FakeIdClock()),
        exportDirProvider.overrideWith((ref) async => dir),
        shareFileProvider.overrideWithValue((share ?? ShareRecorder()).call),
      ],
      child: TanCareApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

/// Removes the widget tree so drift stream subscriptions are cancelled
/// before the database closes.
Future<void> unmount(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await db.close();
}
