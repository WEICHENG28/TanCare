import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';

/// The language choice (F0.8 AC3).
enum LanguageChoice {
  /// Follow the device.
  system('system'),

  /// Traditional Chinese (Taiwan).
  zhTw('zh_TW'),

  /// English.
  en('en');

  new(this.code);

  /// Stored code.
  final String code;
}

/// Consent purposes (PRIVACY section 2). All default to off.
enum ConsentPurpose {
  /// Donate chosen photos, de-identified, to the open research dataset.
  photoDonation('photo_donation'),

  /// Let a chosen vet see the visit summary or report back a diagnosis.
  caseSharing('case_sharing'),

  /// Encrypted cloud backup (Phase 2).
  cloudBackup('cloud_backup'),

  /// Send free-text questions to a cloud LLM (Phase 2, optional).
  llmCloud('llm_cloud'),

  /// Anonymous crash reports.
  crashReports('crash_reports');

  new(this.code);

  /// Stored code.
  final String code;
}

/// Version of the privacy text shown on the consent page. Bump it whenever
/// that text changes so older consents can be told apart.
const String privacyPolicyVersion = '0.1.0-draft';

/// Daily check-in reminder (F0.2 AC4). Off until the owner turns it on.
@immutable
class ReminderSetting {
  /// Creates a setting.
  const new({required this.enabled, required this.hour, required this.minute});

  /// Parses [code]; anything malformed is [off].
  factory parse(String? code) {
    final match = RegExp(r'^(on|off) ([01]\d|2[0-3]):([0-5]\d)$')
        .firstMatch(code ?? '');
    if (match == null) return off;
    return ReminderSetting(
      enabled: match[1] == 'on',
      hour: int.parse(match[2]!),
      minute: int.parse(match[3]!),
    );
  }

  /// Off, at 20:00 when turned on.
  static const ReminderSetting off = ReminderSetting(
    enabled: false,
    hour: 20,
    minute: 0,
  );

  /// Whether the reminder is on.
  final bool enabled;

  /// Local hour, 0–23.
  final int hour;

  /// Local minute, 0–59.
  final int minute;

  /// Stored form, e.g. `on 20:00`.
  String get code =>
      '${enabled ? 'on' : 'off'} '
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is ReminderSetting && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Reads and writes settings and consent records (F0.8).
class SettingsRepository {
  /// Creates the repository.
  const new(this._db, this._clock);

  final AppDatabase _db;
  final IdClock _clock;

  static const _languageKey = 'language';

  /// The language choice; [LanguageChoice.system] until the user picks one.
  Stream<LanguageChoice> watchLanguage() {
    final query = _db.select(_db.appSettings)
      ..where((t) => t.key.equals(_languageKey));
    return query.watchSingleOrNull().map(
      (row) => LanguageChoice.values.firstWhere(
        (c) => c.code == row?.value,
        orElse: () => LanguageChoice.system,
      ),
    );
  }

  /// Stores the language choice.
  Future<void> setLanguage(LanguageChoice choice) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _languageKey,
            value: choice.code,
            updatedAt: _clock.now(),
          ),
        );
  }

  static const _clinicCountyKey = 'clinic_county';

  /// The county the owner picked in the clinic list, or null for all.
  Stream<String?> watchClinicCounty() {
    final query = _db.select(_db.appSettings)
      ..where((t) => t.key.equals(_clinicCountyKey));
    return query.watchSingleOrNull().map((row) => row?.value);
  }

  /// Stores the clinic-list county; null clears it.
  Future<void> setClinicCounty(String? county) async {
    if (county == null) {
      await (_db.delete(
        _db.appSettings,
      )..where((t) => t.key.equals(_clinicCountyKey))).go();
      return;
    }
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _clinicCountyKey,
            value: county,
            updatedAt: _clock.now(),
          ),
        );
  }

  static const _reminderKey = 'checkin_reminder';

  /// The check-in reminder setting.
  Stream<ReminderSetting> watchReminder() {
    final query = _db.select(_db.appSettings)
      ..where((t) => t.key.equals(_reminderKey));
    return query.watchSingleOrNull().map(
      (row) => ReminderSetting.parse(row?.value),
    );
  }

  /// The check-in reminder setting, read once.
  Future<ReminderSetting> reminder() async {
    final query = _db.select(_db.appSettings)
      ..where((t) => t.key.equals(_reminderKey));
    return ReminderSetting.parse((await query.getSingleOrNull())?.value);
  }

  /// Stores the check-in reminder setting.
  Future<void> setReminder(ReminderSetting setting) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _reminderKey,
            value: setting.code,
            updatedAt: _clock.now(),
          ),
        );
  }

  /// The current consent state per purpose: the newest record wins, and a
  /// purpose without records is off.
  Stream<Map<ConsentPurpose, bool>> watchConsents() {
    final query = _db.select(_db.consentRecords)
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().map((rows) {
      final state = {for (final p in ConsentPurpose.values) p: false};
      for (final row in rows) {
        for (final p in ConsentPurpose.values) {
          if (p.code == row.purpose) state[p] = row.granted;
        }
      }
      return state;
    });
  }

  /// Records a grant or a revocation (S8: granular and revocable). History
  /// is kept: each change adds a row.
  Future<void> setConsent(ConsentPurpose purpose, {required bool granted}) {
    final now = _clock.now();
    return _db
        .into(_db.consentRecords)
        .insert(
          ConsentRecordsCompanion.insert(
            id: _clock.newId(),
            purpose: purpose.code,
            granted: granted,
            grantedAt: Value(granted ? now : null),
            revokedAt: Value(granted ? null : now),
            policyVersion: privacyPolicyVersion,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }
}
