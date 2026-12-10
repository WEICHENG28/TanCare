/// TanCare triage engine.
///
/// The only place where care levels are decided (S1). Pure Dart: no
/// Flutter, no database, no network. Inputs are immutable values; outputs
/// are `TriageResult`s, which only this package can construct.
library;

export 'src/anomaly.dart'
    show
        AnomalyFinding,
        AnomalyReport,
        AnomalyStatus,
        AnomalyUnavailable,
        evaluateAnomalies;
export 'src/baseline.dart'
    show
        Baseline,
        BaselineStatus,
        MetricPoint,
        TimeRange,
        baselineAlgorithmVersion,
        baselineMinDays,
        baselineStaleAfter,
        baselineWindowDays,
        computeBaseline;
export 'src/content.dart'
    show
        ClinicalRule,
        ConditionType,
        ContentFormatException,
        ContentMode,
        ReviewStatus,
        RuleKind,
        RuleSet;
export 'src/engine.dart'
    show
        Candidate,
        Likelihood,
        ReasonCode,
        TriageReason,
        TriageResult,
        engineVersion,
        guardedTriage,
        provisionalFollowUp,
        screenRedFlagChecklist,
        screenRedFlags;
export 'src/level.dart' show TriageLevel;
export 'src/life_stage.dart'
    show LifeStage, LifeStageQuery, LifeStageResult, LifeStageTable;
export 'src/refs.dart' show ModuleRef, RuleRef;
