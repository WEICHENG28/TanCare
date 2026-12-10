import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:tancare/app.dart';
import 'package:tancare/core/photo_picker.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/core/reminders.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart';
import 'package:tancare/features/avatar/coat_colors.dart';
import 'package:tancare/features/avatar/coat_picker.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/features/settings/settings_page.dart';
import 'package:triage_engine/triage_engine.dart';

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

/// Records reminder scheduling instead of using the device.
class FakeReminderScheduler implements ReminderScheduler {
  new({this.allow = true});

  /// Whether permission is granted.
  bool allow;

  /// Scheduled (hour, minute, title, body), newest last.
  final List<(int, int, String, String)> scheduled = [];

  /// Number of cancel calls.
  int cancels = 0;

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async => scheduled.add((hour, minute, title, body));

  @override
  Future<void> cancel() async => cancels++;

  /// One-off notifications by ID: (time, title, body).
  final Map<int, (DateTime, String, String)> once = {};

  /// Number of cancelAll calls.
  int cancelAlls = 0;

  /// Makes scheduling throw.
  bool fail = false;

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    if (fail) throw StateError('no notifications');
    once[id] = (at, title, body);
  }

  @override
  Future<void> cancelOnce(int id) async => once.remove(id);

  @override
  Future<void> cancelAll() async {
    cancelAlls++;
    once.clear();
  }
}

/// Records URLs instead of opening them.
class UrlRecorder {
  final List<Uri> opened = [];

  /// What opening returns.
  bool succeed = true;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return succeed;
  }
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
  FakeReminderScheduler? reminders,
  UrlRecorder? urls,
  FakePhotoPicker? photos,
  List<Override> overrides = const [],
  double textScale = 1,
  bool avatarMotion = false,
  Future<List<String>?> Function(Uint8List)? coatExtractor,
}) async {
  // A tall phone-sized screen so whole pages are built.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = deviceLocales;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // rootBundle caches loads; a future cached by an earlier test never
  // completes in this test's fake-async zone.
  rootBundle.clear();
  final dir = exportDir ?? Directory.systemTemp.createTempSync('tancare_x_');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        idClockProvider.overrideWithValue(clock ?? FakeIdClock()),
        exportDirProvider.overrideWith((ref) async => dir),
        shareFileProvider.overrideWithValue((share ?? ShareRecorder()).call),
        reminderSchedulerProvider.overrideWithValue(
          reminders ?? FakeReminderScheduler(),
        ),
        openUrlProvider.overrideWithValue((urls ?? UrlRecorder()).call),
        photoPickerProvider.overrideWithValue(photos ?? FakePhotoPicker()),
        // A looping animation never lets pumpAndSettle finish.
        avatarMotionProvider.overrideWithValue(avatarMotion),
        // Without an isolate, so fake time is enough.
        coatExtractorProvider.overrideWithValue(
          coatExtractor ?? (bytes) async => extractCoatColors(bytes),
        ),
        ...overrides,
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

/// Scrolls the page until [finder] is built, then fully on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  // `.first` on a finder with no match throws instead of finding nothing.
  bool built() {
    try {
      return finder.evaluate().isNotEmpty;
      // Thrown by `.first` with no match; flutter_test offers no other way.
      // ignore: avoid_catching_errors
    } on StateError {
      return false;
    }
  }

  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 50 && !built(); i++) {
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Anomaly rules with test numbers (not clinical values): food at 0 for
/// 12 hours → [foodLevel]; droppings at 0 for 12 hours → [fecesLevel].
RuleSet testAnomalyRules({
  String foodLevel = 'emergency',
  String fecesLevel = 'urgent',
  bool pendingFeces = false,
}) {
  Map<String, Object?> rule(String id, String metric, String level, num? h) => {
    'id': id,
    'version': '9.9.9',
    'condition': {
      'type': 'absolute_zero_for_hours',
      'metric': metric,
      'params': {'hours': h},
    },
    'level': level,
    'review_status': 'draft',
    'rationale': {'zh-TW': '測試說明 $id', 'en': 'Test reason $id'},
    'owner_guidance': {'zh-TW': '測試建議 $id', 'en': 'Test advice $id'},
  };
  return RuleSet.fromJson({
    'file_id': 'rabbit.anomaly',
    'species': 'rabbit',
    'kind': 'anomaly',
    'rules': [
      rule('an.rabbit.t_food', 'food_intake', foodLevel, 12),
      rule(
        'an.rabbit.t_feces',
        'feces_count',
        fecesLevel,
        pendingFeces ? null : 12,
      ),
    ],
  }, mode: ContentMode.debug);
}

/// A small valid PNG, used as photo bytes in tests.
final Uint8List testPhotoBytes = img.encodePng(
  img.Image(width: 4, height: 3)..clear(img.ColorRgb8(200, 120, 40)),
);

/// Returns [testPhotoBytes] (or null when [cancel]) and records sources.
class FakePhotoPicker implements PhotoPicker {
  /// Whether the owner cancels.
  bool cancel = false;

  /// Sources asked for.
  final List<PhotoSource> asked = [];

  @override
  Future<PhotoDraft?> pick(PhotoSource source) async {
    asked.add(source);
    return cancel ? null : PhotoDraft(testPhotoBytes);
  }
}
