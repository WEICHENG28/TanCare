import 'dart:convert';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show FutureProviderFamily, StreamProviderFamily;
import 'package:tancare/core/photo_picker.dart';
import 'package:tancare/core/reminders.dart';
import 'package:tancare/data/avatar_status.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/clinics.dart';
import 'package:tancare/data/contribution_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/export_service.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/timeline_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:tancare/workflows/red_flag_workflow.dart';
import 'package:triage_engine/triage_engine.dart';
import 'package:uuid/uuid.dart';

/// The open database. Overridden in `main` (and in tests).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Real clock and UUID v7 IDs.
class SystemIdClock implements IdClock {
  /// Creates the clock.
  const new();

  static const _uuid = Uuid();

  @override
  DateTime now() => DateTime.now().toUtc();

  @override
  String newId() => _uuid.v7();
}

/// Time and ID source. Overridden in tests.
final idClockProvider = Provider<IdClock>((ref) => const SystemIdClock());

/// Pets.
final petRepositoryProvider = Provider<PetRepository>(
  (ref) =>
      PetRepository(ref.watch(databaseProvider), ref.watch(idClockProvider)),
);

/// Settings and consent.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(
    ref.watch(databaseProvider),
    ref.watch(idClockProvider),
  ),
);

/// Data export.
final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(ref.watch(databaseProvider)),
);

/// All pets.
final petsProvider = StreamProvider<List<Pet>>(
  (ref) => ref.watch(petRepositoryProvider).watchAll(),
);

/// One pet by ID.
final StreamProviderFamily<Pet?, String> petProvider =
    StreamProvider.family<Pet?, String>(
      (ref, id) => ref.watch(petRepositoryProvider).watch(id),
    );

/// The language choice.
final languageProvider = StreamProvider<LanguageChoice>(
  (ref) => ref.watch(settingsRepositoryProvider).watchLanguage(),
);

/// Consent state per purpose.
final consentsProvider = StreamProvider<Map<ConsentPurpose, bool>>(
  (ref) => ref.watch(settingsRepositoryProvider).watchConsents(),
);

/// Debug builds may use draft clinical content; release builds only
/// vet_approved content (S6).
final contentModeProvider = Provider<ContentMode>(
  (ref) => kReleaseMode ? ContentMode.release : ContentMode.debug,
);

/// The life-stage table bundled from `clinical/species/life_stages.json`.
/// `null` when it cannot be loaded; every life stage is then unknown.
final lifeStageTableProvider = FutureProvider<LifeStageTable?>((ref) async {
  final mode = ref.watch(contentModeProvider);
  try {
    final text = await rootBundle.loadString(
      'assets/clinical/life_stages.json',
    );
    return LifeStageTable.fromJson(jsonDecode(text), mode: mode);
  } on Object {
    return null;
  }
});

/// Check-ins, baselines and alerts.
final checkInRepositoryProvider = Provider<CheckInRepository>(
  (ref) => CheckInRepository(
    ref.watch(databaseProvider),
    ref.watch(idClockProvider),
  ),
);

/// The newest check-ins of one pet.
final StreamProviderFamily<List<CheckIn>, String> recentCheckInsProvider =
    StreamProvider.family<List<CheckIn>, String>(
      (ref, petId) => ref.watch(checkInRepositoryProvider).watchRecent(petId),
    );

/// Stored baselines of one pet.
final StreamProviderFamily<List<BaselineRow>, String> baselinesProvider =
    StreamProvider.family<List<BaselineRow>, String>(
      (ref, petId) =>
          ref.watch(checkInRepositoryProvider).watchBaselines(petId),
    );

/// Unacknowledged alerts of one pet.
final StreamProviderFamily<List<AlertRow>, String> openAlertsProvider =
    StreamProvider.family<List<AlertRow>, String>(
      (ref, petId) =>
          ref.watch(checkInRepositoryProvider).watchOpenAlerts(petId),
    );

/// One alert by ID.
final StreamProviderFamily<AlertRow?, String> alertProvider =
    StreamProvider.family<AlertRow?, String>(
      (ref, id) => ref.watch(checkInRepositoryProvider).watchAlert(id),
    );

/// Bundled clinical rules of one file, e.g. `rabbit.anomaly`. `null` when
/// the file does not exist or cannot be read: the app then says automatic
/// alerts are unavailable (S3).
final FutureProviderFamily<RuleSet?, String> ruleSetProvider =
    FutureProvider.family<RuleSet?, String>((ref, fileId) async {
      final mode = ref.watch(contentModeProvider);
      try {
        final text = await rootBundle.loadString(
          'assets/clinical/$fileId.json',
        );
        return RuleSet.fromJson(jsonDecode(text), mode: mode);
      } on Object {
        return null;
      }
    });

/// The check-in reminder setting.
final reminderProvider = StreamProvider<ReminderSetting>(
  (ref) => ref.watch(settingsRepositoryProvider).watchReminder(),
);

/// The device reminder scheduler. Overridden in tests.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalNotificationScheduler(),
);

/// Triage sessions.
final triageRepositoryProvider = Provider<TriageRepository>(
  (ref) =>
      TriageRepository(ref.watch(databaseProvider), ref.watch(idClockProvider)),
);

/// The red-flag check and its follow-ups.
final redFlagWorkflowProvider = Provider<RedFlagWorkflow>(
  (ref) => RedFlagWorkflow(
    ref.watch(triageRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
    ref.watch(idClockProvider),
  ),
);

/// One triage session.
final StreamProviderFamily<TriageSessionRow?, String> triageSessionProvider =
    StreamProvider.family<TriageSessionRow?, String>(
      (ref, id) => ref.watch(triageRepositoryProvider).watch(id),
    );

/// Follow-ups still waiting for an answer, all pets.
final openFollowUpsProvider = StreamProvider<List<TriageSessionRow>>(
  (ref) => ref.watch(triageRepositoryProvider).watchOpenFollowUps(),
);

/// Visits, prescriptions and photos (F0.5).
final visitRepositoryProvider = Provider<VisitRepository>(
  (ref) =>
      VisitRepository(ref.watch(databaseProvider), ref.watch(idClockProvider)),
);

/// Photo contributions (M0.10, ADR 0010).
final contributionRepositoryProvider = Provider<ContributionRepository>(
  (ref) => ContributionRepository(
    ref.watch(databaseProvider),
    ref.watch(idClockProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

/// Every contribution, newest first.
final contributionsProvider = StreamProvider<List<PhotoContributionRow>>(
  (ref) => ref.watch(contributionRepositoryProvider).watchAll(),
);

/// Packages already shared, newest first.
final sentPackagesProvider = StreamProvider<List<SentPackage>>(
  (ref) => ref.watch(contributionRepositoryProvider).watchSent(),
);

/// The contribution of one photo, if any.
final StreamProviderFamily<PhotoContributionRow?, String>
contributionForPhotoProvider =
    StreamProvider.family<PhotoContributionRow?, String>(
      (ref, photoId) =>
          ref.watch(contributionRepositoryProvider).watchForPhoto(photoId),
    );

/// The pet timeline (F0.5 AC1).
final timelineRepositoryProvider = Provider<TimelineRepository>(
  (ref) => TimelineRepository(ref.watch(databaseProvider)),
);

/// A pet's timeline, newest first.
final StreamProviderFamily<List<TimelineEvent>, String> timelineProvider =
    StreamProvider.family<List<TimelineEvent>, String>(
      (ref, petId) => ref.watch(timelineRepositoryProvider).watch(petId),
    );

/// Picks or takes a photo; overridden in tests.
final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => const DevicePhotoPicker(),
);

/// The bundled clinic list (F0.6), or null when it cannot be read (the
/// clinic page then offers only the map search, S3).
final clinicListProvider = FutureProvider<ClinicList?>((ref) async {
  try {
    final text = await rootBundle.loadString('assets/clinical/tw.clinics.json');
    return ClinicList.fromJson(jsonDecode(text) as Map<String, Object?>);
  } on Object {
    return null;
  }
});

/// The county picked in the clinic list, or null for all.
final clinicCountyProvider = StreamProvider<String?>(
  (ref) => ref.watch(settingsRepositoryProvider).watchClinicCounty(),
);

/// The font embedded in visit summary PDFs (Noto Sans TC, OFL).
final pdfFontProvider = FutureProvider<ByteData>(
  (ref) => rootBundle.load('assets/fonts/NotoSansTC-Regular.ttf'),
);

/// Avatar status.
final avatarRepositoryProvider = Provider<AvatarRepository>(
  (ref) => AvatarRepository(ref.watch(databaseProvider)),
);

/// A pet's avatar status (F0.7 AC2), updated with its records.
final StreamProviderFamily<AvatarStatus, String> avatarStatusProvider =
    StreamProvider.family<AvatarStatus, String>((ref, petId) {
      final clock = ref.watch(idClockProvider);
      return ref.watch(avatarRepositoryProvider).watch(petId, clock.now);
    });
