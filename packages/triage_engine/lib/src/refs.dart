import 'package:meta/meta.dart';

/// A reference to one clinical rule at one version (S7).
@immutable
final class RuleRef {
  /// Creates a reference to rule [id] at [version].
  const new(this.id, this.version);

  /// The rule ID, for example `rf.rabbit.bloat`.
  final String id;

  /// The rule's semantic version.
  final String version;

  /// The `{id, version}` map stored in `TriageSession.rule_refs`.
  Map<String, String> toJson() => {'id': id, 'version': version};

  @override
  bool operator ==(Object other) =>
      other is RuleRef && other.id == id && other.version == version;

  @override
  int get hashCode => Object.hash(id, version);

  @override
  String toString() => '$id@$version';
}

/// A reference to one disease module at one version (S7).
@immutable
final class ModuleRef {
  /// Creates a reference to module [id] at [version].
  const new(this.id, this.version);

  /// The module ID from `modules/registry.json`.
  final String id;

  /// The module's version.
  final String version;

  /// The `{id, version}` map stored in `TriageSession.module_refs`.
  Map<String, String> toJson() => {'id': id, 'version': version};

  @override
  bool operator ==(Object other) =>
      other is ModuleRef && other.id == id && other.version == version;

  @override
  int get hashCode => Object.hash(id, version);

  @override
  String toString() => '$id@$version';
}
