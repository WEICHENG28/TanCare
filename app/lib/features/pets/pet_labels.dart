import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// User-facing labels for coded pet fields.
extension PetLabels on AppLocalizations {
  /// Species name.
  String species(Species s) => switch (s) {
    Species.rabbit => speciesRabbit,
    Species.hamster => speciesHamster,
    Species.guineaPig => speciesGuineaPig,
    Species.tortoise => speciesTortoise,
    Species.parrot => speciesParrot,
    Species.other => speciesOther,
  };

  /// Hamster kind name.
  String hamsterKind(HamsterKind k) => switch (k) {
    HamsterKind.syrian => hamsterSyrian,
    HamsterKind.winterWhite => hamsterWinterWhite,
    HamsterKind.campbell => hamsterCampbell,
    HamsterKind.roborovski => hamsterRoborovski,
    HamsterKind.other => hamsterOther,
  };

  /// Sex label.
  String sex(Sex s) => switch (s) {
    Sex.male => sexMale,
    Sex.female => sexFemale,
    Sex.unknown => valueUnknown,
  };

  /// Neuter status label.
  String neutered(Neutered n) => switch (n) {
    Neutered.yes => neuteredYes,
    Neutered.no => neuteredNo,
    Neutered.unknown => valueUnknown,
  };

  /// Size class label.
  String sizeClass(SizeClass? s) => switch (s) {
    SizeClass.small => sizeSmall,
    SizeClass.medium => sizeMedium,
    SizeClass.large => sizeLarge,
    null => valueUnknown,
  };

  /// Ear type label.
  String earType(EarType? e) => switch (e) {
    EarType.erect => earErect,
    EarType.lop => earLop,
    null => valueUnknown,
  };

  /// Life stage label.
  String lifeStage(LifeStage s) => switch (s) {
    LifeStage.juvenile => lifeStageJuvenile,
    LifeStage.adult => lifeStageAdult,
    LifeStage.senior => lifeStageSenior,
    LifeStage.unknown => lifeStageUnknown,
  };

  /// Subspecies or breed for display: hamster codes become names.
  String? subspeciesOrBreed(Species s, String? value) {
    if (value == null) return null;
    if (s == Species.hamster) {
      final kind = fromCode(HamsterKind.values, value);
      if (kind != null) return hamsterKind(kind);
    }
    return value;
  }

  /// "2 years 3 months" from [birth] to [today], with "about" when
  /// estimated.
  String age(DateTime birth, DateTime today, {required bool estimated}) {
    final (:years, :months) = calendarAge(birth, today);
    final text = years == 0 ? ageMonths(months) : ageYearsMonths(years, months);
    return estimated ? ageEstimated(text) : text;
  }
}
