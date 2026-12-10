/// Coded pet fields (DATA_MODEL `Pet`). Codes are what the database stores;
/// labels come from the ARB files.
library;

/// A value with a stable database code.
abstract interface class Coded {
  /// Database code.
  String get code;
}

/// Looks up [code] in [values]; returns `null` when it is unknown.
T? fromCode<T extends Coded>(List<T> values, String? code) {
  for (final v in values) {
    if (v.code == code) return v;
  }
  return null;
}

/// Species. Rabbit and hamster are supported in Phase 0–1 (PRD section 4);
/// the others can keep records but get no health judgements.
enum Species implements Coded {
  rabbit('rabbit'),
  hamster('hamster'),
  guineaPig('guinea_pig'),
  tortoise('tortoise'),
  parrot('parrot'),
  other('other');

  new(this.code);

  @override
  final String code;

  /// Whether this phase gives this species any health judgement.
  bool get supportedInCurrentPhase => this == rabbit || this == hamster;
}

/// Hamster subspecies codes shown in the form (PRD section 4).
enum HamsterKind implements Coded {
  syrian('syrian'),
  winterWhite('winter_white'),
  campbell('campbell'),
  roborovski('roborovski'),
  other('other');

  new(this.code);

  @override
  final String code;
}

/// Sex.
enum Sex implements Coded {
  male('male'),
  female('female'),
  unknown('unknown');

  new(this.code);

  @override
  final String code;
}

/// Neuter status.
enum Neutered implements Coded {
  yes('yes'),
  no('no'),
  unknown('unknown');

  new(this.code);

  @override
  final String code;
}

/// Body size class (rabbits).
enum SizeClass implements Coded {
  small('small'),
  medium('medium'),
  large('large');

  new(this.code);

  @override
  final String code;
}

/// Ear carriage (rabbits).
enum EarType implements Coded {
  erect('erect'),
  lop('lop');

  new(this.code);

  @override
  final String code;
}
