import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/wear_source.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/domain/models/job_error.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/domain/models/wear_fact.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_audit_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_jobs_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_models_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_overview_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_wear_facts_repository.dart';

final DateTime _now = DateTime.utc(2026, 12, 6, 12);

AdminJob testJob({
  String id = 'job-1',
  AdminJobKind kind = AdminJobKind.embedMissing,
  AdminJobStatus status = AdminJobStatus.running,
  int total = 100,
  int processed = 40,
  int failed = 0,
  int attempt = 1,
  String conflictGroup = 'embeddings',
  JobParameters parameters = JobParameters.none,
  Map<String, int> summary = const {},
  List<JobError> errors = const [],
  String? errorMessage,
  double? itemsPerMinute,
  DateTime? estimatedFinishAt,
  bool cancelRequested = false,
}) => AdminJob(
  id: id,
  kind: kind,
  conflictGroup: conflictGroup,
  status: status,
  parameters: parameters,
  total: total,
  processed: processed,
  failed: failed,
  attempt: attempt,
  cancelRequested: cancelRequested,
  recentErrors: errors,
  summary: summary,
  createdAt: _now,
  errorMessage: errorMessage,
  startedAt: _now,
  finishedAt: status.settled ? _now.add(const Duration(minutes: 5)) : null,
  itemsPerMinute: itemsPerMinute,
  estimatedFinishAt: estimatedFinishAt,
);

AuditSuggestion testSuggestion({
  AuditAttribute attribute = AuditAttribute.gender,
  String? current = 'Men',
  String suggested = 'Women',
  double confidence = 0.9,
}) => AuditSuggestion(
  attribute: attribute,
  suggested: suggested,
  confidence: confidence,
  differsFromCurrent: current != suggested,
  current: current,
  top: [RankedOption(value: suggested, probability: confidence)],
);

CatalogAudit testAudit({
  String id = 'audit-1',
  AuditVerdict verdict = AuditVerdict.fix,
  AuditReviewStatus status = AuditReviewStatus.open,
  String? name = 'Navy shirt',
  AuditRole role = AuditRole.top,
  List<AuditSuggestion>? suggestions,
  List<AuditChange> appliedChanges = const [],
}) => CatalogAudit(
  auditId: id,
  product: AuditProduct(
    productId: 'product-$id',
    retired: false,
    name: name,
    role: role,
    gender: 'Men',
    baseColour: 'Blue',
    basePrice: 29.9,
    currency: 'EUR',
  ),
  classifierModel: 'nace-ai/drex-max-v2',
  verdict: verdict,
  reviewStatus: status,
  score: 0.4,
  scores: const {
    AuditCheck.singleItem: 0.95,
    AuditCheck.gender: 0.3,
    AuditCheck.baseColour: 0.4,
  },
  thresholds: const {AuditCheck.gender: 0.5, AuditCheck.baseColour: 0.5},
  suggestions:
      suggestions ??
      [
        testSuggestion(),
        testSuggestion(
          attribute: AuditAttribute.baseColour,
          current: 'Blue',
          suggested: 'Navy Blue',
          confidence: 0.8,
        ),
      ],
  appliedChanges: appliedChanges,
  createdAt: _now,
  reviewedAt: status == AuditReviewStatus.open ? null : _now,
);

AdminModels testModels({EmbeddingShadow? shadow}) => AdminModels(
  roles: const [
    ModelChoice(
      role: ModelRole.chat,
      activeModel: 'openai/gpt-oss-120b',
      selectable: true,
      allowedModels: ['openai/gpt-oss-120b', 'openai/gpt-oss-20b'],
    ),
    ModelChoice(
      role: ModelRole.classifier,
      activeModel: 'nace-ai/drex-max-v2',
      selectable: true,
      allowedModels: ['nace-ai/drex-max-v2'],
    ),
    ModelChoice(
      role: ModelRole.embedding,
      activeModel: 'Qwen/Qwen3-Embedding-4B',
      selectable: false,
      allowedModels: ['Qwen/Qwen3-Embedding-4B', 'Qwen/Qwen3-Embedding-8B'],
    ),
  ],
  guardModel: 'meta-llama/Llama-Guard-4-12B',
  shadow:
      shadow ??
      const EmbeddingShadow(
        previousActive: false,
        filled: 0,
        total: 0,
        indexReady: false,
        complete: false,
      ),
);

const EmbeddingShadow testShadow = EmbeddingShadow(
  previousActive: false,
  filled: 44000,
  total: 44000,
  indexReady: true,
  complete: true,
  model: 'Qwen/Qwen3-Embedding-8B',
);

AdminOverview testOverview({
  List<AdminJob> jobs = const [],
  FeedOverview feed = const FeedOverview(popularOutfits: 0),
}) => AdminOverview(
  catalog: const CatalogHealth(
    products: 44000,
    enriched: 43000,
    embedded: 43500,
    missingEmbedding: 320,
    retired: 180,
    audited: 12000,
    auditable: 43000,
    openAudits: {
      AuditVerdict.fix: 120,
      AuditVerdict.review: 30,
      AuditVerdict.retire: 8,
    },
    wearProfiled: 12000,
    wearProfilable: 38000,
  ),
  models: testModels(),
  jobs: jobs,
  health: const SystemHealth(redisUp: true, databaseSizeBytes: 536870912),
  feed: feed,
);

final class FakeAdminOverviewRepository implements AdminOverviewRepository {
  new([AdminOverview? overview]) : current = overview ?? testOverview();

  AdminOverview current;
  int reads = 0;
  AppFailure? failure;

  @override
  Future<AdminOverview> overview() async {
    reads++;
    if (failure case final failure?) {
      throw failure;
    }
    return current;
  }
}

final class FakeAdminJobsRepository implements AdminJobsRepository {
  new({List<AdminJob>? jobs, List<JobTypeInfo>? types})
    : jobs = jobs ?? [],
      typeInfos =
          types ??
          [
            const JobTypeInfo(
              kind: AdminJobKind.embedMissing,
              conflictGroup: 'embeddings',
              parameters: {JobParameter.limit},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.reembedAll,
              conflictGroup: 'embeddings',
              parameters: {JobParameter.limit, JobParameter.model},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.catalogAudit,
              conflictGroup: 'audit',
              parameters: {
                JobParameter.limit,
                JobParameter.thresholds,
                JobParameter.reaudit,
              },
            ),
            const JobTypeInfo(
              kind: AdminJobKind.auditBulkApply,
              conflictGroup: 'audit',
              parameters: {JobParameter.minConfidence},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.auditBulkRetire,
              conflictGroup: 'audit',
              parameters: {JobParameter.maxScore},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.auditPinRepair,
              conflictGroup: 'audit',
              parameters: {JobParameter.dryRun},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.wearProfile,
              conflictGroup: 'wear-profile',
              parameters: {JobParameter.limit, JobParameter.mode},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.outfitRescore,
              conflictGroup: 'outfits',
              parameters: {},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.clearOutfitCache,
              conflictGroup: 'cache',
              parameters: {},
            ),
            const JobTypeInfo(
              kind: AdminJobKind.dropRetiredFeedEntries,
              conflictGroup: 'feed',
              parameters: {},
            ),
          ];

  final List<AdminJob> jobs;
  final List<JobTypeInfo> typeInfos;
  final List<(AdminJobKind, JobParameters)> started = [];
  final List<String> cancelled = [];
  final List<String> resumed = [];
  final List<String> reads = [];

  /// The types asked for by each list call.
  final List<Set<AdminJobKind>> listed = [];

  /// What the next calls throw, by operation.
  AppFailure? typesFailure;
  AppFailure? listFailure;
  AppFailure? startFailure;
  AppFailure? actionFailure;

  /// What a job looks like on each following read, in order.
  final List<AdminJob> script = [];

  @override
  Future<List<JobTypeInfo>> types() async {
    if (typesFailure case final failure?) {
      throw failure;
    }
    return typeInfos;
  }

  @override
  Future<Paged<AdminJob>> list({
    AdminJobStatus? status,
    Set<AdminJobKind> types = const {},
    int page = 0,
    int? size,
  }) async {
    if (listFailure case final failure?) {
      throw failure;
    }
    listed.add(types);
    final items = [
      for (final job in jobs)
        if ((status == null || job.status == status) &&
            (types.isEmpty || types.contains(job.kind)))
          job,
    ];
    return Paged(
      items: items.take(size ?? PagingTuning.pageSize).toList(),
      pageIndex: 0,
      totalCount: items.length,
      hasMore: false,
    );
  }

  @override
  Future<AdminJob> get(String id) async {
    reads.add(id);
    if (script.isNotEmpty) {
      return script.length > 1 ? script.removeAt(0) : script.first;
    }
    return jobs.firstWhere((job) => job.id == id);
  }

  @override
  Future<AdminJob> start(AdminJobKind kind, JobParameters parameters) async {
    if (startFailure case final failure?) {
      throw failure;
    }
    started.add((kind, parameters));
    final job = testJob(
      id: 'started-${started.length}',
      kind: kind,
      status: AdminJobStatus.queued,
      processed: 0,
      parameters: parameters,
    );
    jobs.insert(0, job);
    return job;
  }

  @override
  Future<AdminJob> cancel(String id) async {
    if (actionFailure case final failure?) {
      throw failure;
    }
    cancelled.add(id);
    return jobs
        .firstWhere((job) => job.id == id)
        .copyWith(status: AdminJobStatus.cancelling);
  }

  @override
  Future<AdminJob> resume(String id) async {
    if (actionFailure case final failure?) {
      throw failure;
    }
    resumed.add(id);
    return jobs
        .firstWhere((job) => job.id == id)
        .copyWith(status: AdminJobStatus.running);
  }
}

final class FakeAdminModelsRepository implements AdminModelsRepository {
  new([AdminModels? models]) : current = models ?? testModels();

  AdminModels current;
  final List<(ModelRole, String)> selections = [];
  int activations = 0;
  int rollBacks = 0;
  int discards = 0;
  AppFailure? failure;

  void _check() {
    if (failure case final failure?) {
      throw failure;
    }
  }

  @override
  Future<AdminModels> models() async {
    _check();
    return current;
  }

  @override
  Future<AdminModels> select(ModelRole role, String model) async {
    _check();
    selections.add((role, model));
    return current;
  }

  @override
  Future<AdminModels> activateShadow() async {
    _check();
    activations++;
    return current;
  }

  @override
  Future<AdminModels> rollBack() async {
    _check();
    rollBacks++;
    return current;
  }

  @override
  Future<AdminModels> discardShadow() async {
    _check();
    discards++;
    return current;
  }
}

/// A top whose facts include a judged one, a rule one and a manual one.
WearProfile testWearProfile({
  String productId = 'product-1',
  bool profiled = true,
}) => WearProfile(
  productId: productId,
  name: 'Navy shirt',
  articleType: 'Shirts',
  garmentRole: 'TOP',
  profiledAt: profiled ? _now : null,
  facts: [
    const WearFact(
      attribute: WearAttribute.warmth,
      options: ['LIGHT', 'MEDIUM', 'HEAVY'],
      value: 'LIGHT',
      source: WearSource.rule,
    ),
    const WearFact(
      attribute: WearAttribute.formalityLevel,
      options: ['ACTIVE', 'CASUAL', 'SMART', 'FORMAL'],
      value: 'SMART',
      source: WearSource.judge,
      confidence: 0.87,
    ),
    const WearFact(
      attribute: WearAttribute.tradition,
      options: ['WESTERN', 'ETHNIC', 'UNIVERSAL'],
      value: 'WESTERN',
      source: WearSource.keyword,
    ),
    const WearFact(
      attribute: WearAttribute.patternLevel,
      options: ['PLAIN', 'SUBTLE', 'BOLD'],
      value: 'PLAIN',
      source: WearSource.manual,
    ),
    const WearFact(
      attribute: WearAttribute.layerType,
      options: ['UNDERLAYER', 'COLLARED', 'BULKY'],
      value: 'COLLARED',
      source: WearSource.rule,
    ),
  ],
);

final class FakeAdminWearFactsRepository implements AdminWearFactsRepository {
  new([WearProfile? profile]) : current = profile ?? testWearProfile();

  WearProfile current;
  final List<String> reads = [];
  final List<(String, Map<WearAttribute, String>)> saved = [];
  AppFailure? readFailure;
  AppFailure? saveFailure;

  /// How long a read waits, to show the loading state.
  Future<void>? gate;

  @override
  Future<WearProfile> get(String productId) async {
    reads.add(productId);
    await gate;
    if (readFailure case final failure?) {
      throw failure;
    }
    return current;
  }

  @override
  Future<WearProfile> set(
    String productId,
    Map<WearAttribute, String> changes,
  ) async {
    saved.add((productId, changes));
    if (saveFailure case final failure?) {
      throw failure;
    }
    return current = current.copyWith(
      facts: [
        for (final fact in current.facts)
          if (changes[fact.attribute] case final value?)
            fact.copyWith(
              value: value,
              source: WearSource.manual,
              confidence: null,
            )
          else
            fact,
      ],
    );
  }
}

final class FakeAdminAuditRepository implements AdminAuditRepository {
  new({List<CatalogAudit>? open, List<CatalogAudit>? decided})
    : open = open ?? [],
      decided = decided ?? [];

  final List<CatalogAudit> open;
  final List<CatalogAudit> decided;
  final List<(String, Map<AuditAttribute, String>)> applied = [];
  final List<String> retired = [];
  final List<String> dismissed = [];
  final List<String> reverted = [];
  final List<String> reopened = [];
  final List<double> previews = [];
  AppFailure? failure;
  final List<double> retirePreviews = [];

  /// How many findings score at most the asked value.
  int Function(double maxScore) retireCount = (_) => 8;
  BulkPreview preview = const BulkPreview(
    minConfidence: 0.9,
    audits: 40,
    changes: 55,
  );

  void _check() {
    if (failure case final failure?) {
      throw failure;
    }
  }

  CatalogAudit _find(String id) =>
      [...open, ...decided].firstWhere((audit) => audit.auditId == id);

  /// Moves an open audit to the decided ones, as the server does.
  CatalogAudit _decide(String id, AuditReviewStatus status) {
    final audit = _find(id).copyWith(reviewStatus: status);
    open.removeWhere((item) => item.auditId == id);
    decided
      ..removeWhere((item) => item.auditId == id)
      ..add(audit);
    return audit;
  }

  /// Moves a decided audit back to the open ones.
  CatalogAudit _reopen(String id) {
    final audit = _find(id).copyWith(reviewStatus: AuditReviewStatus.open);
    decided.removeWhere((item) => item.auditId == id);
    open
      ..removeWhere((item) => item.auditId == id)
      ..add(audit);
    return audit;
  }

  @override
  Future<Paged<CatalogAudit>> list({
    AuditReviewStatus status = AuditReviewStatus.open,
    AuditVerdict? verdict,
    AuditRole? role,
    int page = 0,
    int? size,
  }) async {
    _check();
    final source = status == AuditReviewStatus.open ? open : decided;
    final items = [
      for (final audit in source)
        if (audit.reviewStatus == status &&
            (verdict == null || audit.verdict == verdict) &&
            (role == null || audit.product.role == role))
          audit,
    ];
    return Paged(
      items: items,
      pageIndex: 0,
      totalCount: items.length,
      hasMore: false,
    );
  }

  @override
  Future<List<VocabularyValue>> vocabulary(AuditAttribute attribute) async =>
      const [
        VocabularyValue(value: 'Navy Blue', frequency: 900),
        VocabularyValue(value: 'Black', frequency: 800),
        VocabularyValue(value: 'Women', frequency: 700),
        VocabularyValue(value: 'Blue', frequency: 600),
      ];

  @override
  Future<CatalogAudit> apply(
    String auditId,
    Map<AuditAttribute, String> changes,
  ) async {
    _check();
    applied.add((auditId, changes));
    return _decide(auditId, AuditReviewStatus.applied);
  }

  @override
  Future<CatalogAudit> retire(String auditId) async {
    _check();
    retired.add(auditId);
    return _decide(auditId, AuditReviewStatus.retired);
  }

  @override
  Future<CatalogAudit> dismiss(String auditId) async {
    _check();
    dismissed.add(auditId);
    return _decide(auditId, AuditReviewStatus.dismissed);
  }

  @override
  Future<CatalogAudit> revert(String auditId) async {
    _check();
    reverted.add(auditId);
    return _reopen(auditId);
  }

  @override
  Future<CatalogAudit> reopen(String auditId) async {
    _check();
    reopened.add(auditId);
    return _reopen(auditId);
  }

  @override
  Future<BulkRetirePreview> bulkRetirePreview(double maxScore) async {
    _check();
    retirePreviews.add(maxScore);
    return BulkRetirePreview(maxScore: maxScore, audits: retireCount(maxScore));
  }

  @override
  Future<BulkPreview> bulkPreview(double minConfidence) async {
    _check();
    previews.add(minConfidence);
    return preview;
  }
}
