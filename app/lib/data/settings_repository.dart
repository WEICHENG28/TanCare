import 'package:drift/drift.dart';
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
