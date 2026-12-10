import 'dart:convert';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show StreamProviderFamily;
import 'package:tancare/data/database.dart';
import 'package:tancare/data/export_service.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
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
