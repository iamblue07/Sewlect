import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/admin/data/mappers/admin_job_mapper.dart';
import 'package:sewlect/features/admin/data/mappers/admin_overview_mapper.dart';
import 'package:sewlect/features/admin/data/mappers/admin_user_mapper.dart';
import 'package:sewlect/features/admin/data/mappers/catalog_audit_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';
import 'package:sewlect/features/admin/domain/enums/job_unavailable_reason.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_profile_mode.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

void main() {
  Map<String, Object?> jobJson({
    String type = 'EMBED_MISSING',
    String status = 'RUNNING',
    Map<String, Object?> parameters = const {},
  }) => {
    'id': 'job-1',
    'type': type,
    'conflictGroup': 'embeddings',
    'status': status,
    'parameters': parameters,
    'total': 100,
    'processed': 40,
    'failed': 2,
    'attempt': 1,
    'cancelRequested': false,
    'recentErrors': [
      {
        'message': 'Timed out',
        'occurredAt': '2026-12-06T12:03:00Z',
        'subjectId': '15970',
      },
    ],
    'summary': {'FIX': 3, 'inputTokens': 900},
    'createdAt': '2026-12-06T12:00:00Z',
    'startedAt': '2026-12-06T12:00:05Z',
    'itemsPerMinute': 420,
    'estimatedFinishAt': '2026-12-06T12:20:00Z',
  };

  group('jobs', () {
    test('a job maps with its progress, errors and summary', () {
      final job = api.AdminJobResponse.fromJson(
        jobJson(
          parameters: {
            'limit': 50,
            'model': 'embed-v3',
            'thresholds': {'name': 0.7},
            'minConfidence': 0.9,
            'reaudit': true,
          },
        ),
      ).toDomain();

      expect(job.id, 'job-1');
      expect(job.kind, AdminJobKind.embedMissing);
      expect(job.status, AdminJobStatus.running);
      expect(job.processed, 40);
      expect(job.failed, 2);
      expect(job.progress, 0.4);
      expect(job.itemsPerMinute, 420);
      expect(job.estimatedFinishAt, DateTime.utc(2026, 12, 6, 12, 20));
      expect(job.recentErrors.single.message, 'Timed out');
      expect(job.recentErrors.single.subjectId, '15970');
      expect(job.summary['FIX'], 3);
      expect(
        job.parameters,
        const JobParameters(
          limit: 50,
          model: 'embed-v3',
          thresholds: {'name': 0.7},
          minConfidence: 0.9,
          reaudit: true,
        ),
      );
    });

    test('an unknown type or status maps to unknown, not a crash', () {
      final job = api.AdminJobResponse.fromJson(
        jobJson(type: 'SOMETHING_NEW', status: 'PAUSED'),
      ).toDomain();

      expect(job.kind, AdminJobKind.unknown);
      expect(job.status, AdminJobStatus.unknown);
    });

    test('a page keeps its paging', () {
      final page = api.AdminJobPageResponse.fromJson({
        'items': [jobJson()],
        'page': 0,
        'size': 20,
        'totalElements': 45,
        'totalPages': 3,
      }).toDomain();

      expect(page.items, hasLength(1));
      expect(page.hasMore, isTrue);
      expect(page.totalElements, 45);
    });

    test('job types keep only the parameters this app knows', () {
      final info = api.JobTypeResponse.fromJson({
        'type': 'CATALOG_AUDIT',
        'labelKey': 'jobs.catalogAudit',
        'conflictGroup': 'audit',
        'parameters': ['limit', 'thresholds', 'reaudit', 'somethingNew'],
        'available': true,
      }).toDomain();

      expect(info.kind, AdminJobKind.catalogAudit);
      expect(info.conflictGroup, 'audit');
      expect(info.parameters, {
        JobParameter.limit,
        JobParameter.thresholds,
        JobParameter.reaudit,
      });
    });

    test('an unavailable type keeps its reason', () {
      final info = api.JobTypeResponse.fromJson({
        'type': 'CATALOG_AUDIT',
        'labelKey': 'jobs.catalogAudit',
        'conflictGroup': 'audit',
        'parameters': <String>[],
        'available': false,
        'unavailableReason': 'PROVIDER_NOT_CONFIGURED',
      }).toDomain();

      expect(info.available, isFalse);
      expect(
        info.unavailableReason,
        JobUnavailableReason.providerNotConfigured,
      );
    });

    test('the new job types and their parameters map', () {
      final pin = api.AdminJobResponse.fromJson(
        jobJson(type: 'AUDIT_PIN_REPAIR', parameters: {'dryRun': true}),
      ).toDomain();
      final wear = api.AdminJobResponse.fromJson(
        jobJson(
          type: 'WEAR_PROFILE',
          parameters: {'limit': 200, 'mode': 'RULES'},
        ),
      ).toDomain();

      expect(pin.kind, AdminJobKind.auditPinRepair);
      expect(pin.parameters, const JobParameters(dryRun: true));
      expect(wear.kind, AdminJobKind.wearProfile);
      expect(
        wear.parameters,
        const JobParameters(limit: 200, mode: WearProfileMode.rulesOnly),
      );
    });

    test('a mode the app does not know is left out', () {
      final wear = api.AdminJobResponse.fromJson(
        jobJson(type: 'WEAR_PROFILE', parameters: {'mode': 'SOMETHING'}),
      ).toDomain();

      expect(wear.parameters.mode, isNull);
    });

    test('job types know the dry run and the mode', () {
      final info = api.JobTypeResponse.fromJson({
        'type': 'WEAR_PROFILE',
        'labelKey': 'jobs.wearProfile',
        'conflictGroup': 'wear',
        'parameters': ['limit', 'mode', 'dryRun'],
        'available': true,
      }).toDomain();

      expect(info.kind, AdminJobKind.wearProfile);
      expect(info.parameters, {
        JobParameter.limit,
        JobParameter.mode,
        JobParameter.dryRun,
      });
    });

    test('start requests carry the dry run and the mode', () {
      final pin = const JobParameters(dryRun: true)
          .toRequest(AdminJobKind.auditPinRepair);
      final wear = const JobParameters(
        limit: 10,
        mode: WearProfileMode.everything,
      ).toRequest(AdminJobKind.wearProfile);

      expect(pin.type, 'AUDIT_PIN_REPAIR');
      expect(pin.dryRun, isTrue);
      expect(pin.mode, isNull);
      expect(wear.type, 'WEAR_PROFILE');
      expect(wear.limit, 10);
      expect(wear.mode, api.StartJobRequestMode.all);
      expect(wear.dryRun, isNull);
    });

    test('the three modes go out as NEW, RULES and ALL', () {
      for (final (mode, wire) in [
        (WearProfileMode.newPieces, 'NEW'),
        (WearProfileMode.rulesOnly, 'RULES'),
        (WearProfileMode.everything, 'ALL'),
      ]) {
        final request = JobParameters(mode: mode)
            .toRequest(AdminJobKind.wearProfile);

        expect(request.mode?.toJson(), wire);
      }
    });

    test('the new job and the cleanup job keep their wire names', () {
      final rescore = api.AdminJobResponse.fromJson(
        jobJson(type: 'OUTFIT_RESCORE'),
      ).toDomain();
      final cleanup = api.AdminJobResponse.fromJson(
        jobJson(type: 'DROP_RETIRED_FEED_ENTRIES'),
      ).toDomain();

      expect(rescore.kind, AdminJobKind.outfitRescore);
      expect(cleanup.kind, AdminJobKind.dropRetiredFeedEntries);
    });

    test('a start request uses the type wire and lowercase check keys', () {
      final request = JobParameters(
        limit: 10,
        thresholds: {AuditCheck.articleType.thresholdKey: 0.6},
        reaudit: true,
      ).toRequest(AdminJobKind.catalogAudit);

      expect(request.type, 'CATALOG_AUDIT');
      expect(request.limit, 10);
      expect(request.thresholds, {'article_type': 0.6});
      expect(request.reaudit, isTrue);
      expect(request.model, isNull);
      expect(request.minConfidence, isNull);
    });
  });

  group('overview and models', () {
    final modelsJson = {
      'roles': [
        {
          'role': 'CHAT',
          'activeModel': 'gemma3:12b',
          'selectable': true,
          'allowedModels': ['gemma3:12b', 'qwen3:8b'],
        },
        {
          'role': 'EMBEDDING',
          'activeModel': 'embed-v2',
          'selectable': false,
          'allowedModels': ['embed-v2'],
        },
      ],
      'guardModel': 'guard-1b',
      'shadow': {
        'model': 'embed-v3',
        'previousActive': false,
        'filled': 100,
        'total': 200,
        'indexReady': false,
        'complete': false,
      },
    };

    test('models map with the shadow', () {
      final models = api.AdminModelsResponse.fromJson(modelsJson).toDomain();

      expect(models.guardModel, 'guard-1b');
      expect(models.roleOf(ModelRole.chat)!.allowedModels, [
        'gemma3:12b',
        'qwen3:8b',
      ]);
      expect(models.roleOf(ModelRole.embedding)!.selectable, isFalse);
      expect(models.roleOf(ModelRole.classifier), isNull);
      expect(models.shadow.model, 'embed-v3');
      expect(models.shadow.progress, 0.5);
      expect(models.shadow.canActivate, isFalse);
    });

    test('a missing shadow model means there is none', () {
      final models = api.AdminModelsResponse.fromJson({
        ...modelsJson,
        'shadow': {
          'previousActive': false,
          'filled': 0,
          'total': 0,
          'indexReady': false,
          'complete': false,
        },
      }).toDomain();

      expect(models.shadow.exists, isFalse);
    });

    test('the overview maps the catalog, the jobs and the health', () {
      final overview = api.AdminOverviewResponse.fromJson({
        'catalog': {
          'products': 44000,
          'enriched': 43000,
          'embedded': 43500,
          'missingEmbedding': 320,
          'retired': 180,
          'audited': 12000,
          'auditable': 43000,
          'openAuditsByVerdict': {'FIX': 120, 'REVIEW': 30, 'NEW_ONE': 5},
          'wearProfiled': 9000,
          'wearProfilable': 38000,
        },
        'models': modelsJson,
        'jobs': [jobJson()],
        'health': {'redisUp': true, 'databaseSizeBytes': 536870912},
        'feed': {
          'popularOutfits': 240,
          'popularityRefreshedAt': '2026-12-19T14:05:00Z',
        },
      }).toDomain();

      expect(overview.catalog.missingEmbedding, 320);
      expect(overview.catalog.auditable, 43000);
      expect(overview.catalog.openOf(AuditVerdict.fix), 120);
      expect(overview.catalog.openOf(AuditVerdict.retire), 0);
      expect(overview.catalog.flagged, 150);
      expect(overview.catalog.wearProfiled, 9000);
      expect(overview.catalog.wearProfilable, 38000);
      expect(overview.jobs.single.id, 'job-1');
      expect(overview.health.redisUp, isTrue);
      expect(overview.health.databaseSizeBytes, 536870912);
      expect(overview.feed.popularOutfits, 240);
      expect(
        overview.feed.popularityRefreshedAt,
        DateTime.utc(2026, 12, 19, 14, 5),
      );
    });

    test('a popularity that was never counted has no refresh time', () {
      final overview = api.AdminOverviewResponse.fromJson({
        'catalog': {
          'products': 1,
          'enriched': 1,
          'embedded': 1,
          'missingEmbedding': 0,
          'retired': 0,
          'audited': 0,
          'auditable': 1,
          'openAuditsByVerdict': <String, int>{},
          'wearProfiled': 0,
          'wearProfilable': 1,
        },
        'models': modelsJson,
        'jobs': <Object>[],
        'health': {'redisUp': true, 'databaseSizeBytes': 1},
        'feed': {'popularOutfits': 0},
      }).toDomain();

      expect(overview.feed.popularOutfits, 0);
      expect(overview.feed.popularityRefreshedAt, isNull);
    });
  });

  group('users', () {
    Map<String, Object?> userJson({String role = 'USER'}) => {
      'id': 'u1',
      'email': 'ana@sewlect.app',
      'displayName': 'Ana',
      'role': role,
      'createdAt': '2026-12-01T10:00:00Z',
      'completedTryons': 3,
      'freeTryonUsed': true,
    };

    test('a user maps with what it did', () {
      final user = api.AdminUserResponse.fromJson(userJson()).toDomain();

      expect(user.id, 'u1');
      expect(user.email, 'ana@sewlect.app');
      expect(user.displayName, 'Ana');
      expect(user.role, AdminUserRole.standard);
      expect(user.createdAt, DateTime.utc(2026, 12, 1, 10));
      expect(user.completedTryons, 3);
      expect(user.freeTryonUsed, isTrue);
    });

    test('the three roles map, and an unknown one is standard', () {
      AdminUserRole roleOf(String role) =>
          api.AdminUserResponse.fromJson(userJson(role: role)).toDomain().role;

      expect(roleOf('USER'), AdminUserRole.standard);
      expect(roleOf('PREMIUM'), AdminUserRole.premium);
      expect(roleOf('ADMIN'), AdminUserRole.admin);
      expect(roleOf('SOMETHING_NEW'), AdminUserRole.standard);
    });

    test('only standard and Premium can be changed', () {
      expect(AdminUserRole.standard.changeable, isTrue);
      expect(AdminUserRole.premium.changeable, isTrue);
      expect(AdminUserRole.admin.changeable, isFalse);
    });

    test('a page keeps its paging', () {
      final page = api.AdminUserPageResponse.fromJson({
        'items': [userJson()],
        'page': 0,
        'size': 20,
        'totalElements': 45,
        'totalPages': 3,
      }).toDomain();

      expect(page.items, hasLength(1));
      expect(page.hasMore, isTrue);
      expect(page.totalElements, 45);
    });
  });

  group('audits', () {
    Map<String, Object?> auditJson() => {
      'auditId': 'audit-1',
      'jobId': 'job-1',
      'product': {
        'productId': 'p1',
        'name': 'Navy shirt',
        'imageUrl': 'https://img.test/p1.jpg',
        'basePrice': 29.9,
        'currency': 'EUR',
        'garmentRole': 'TOP',
        'retired': false,
        'gender': 'Men',
        'baseColour': 'Blue',
        'auditedAt': '2026-12-06T11:00:00Z',
      },
      'classifierModel': 'gemma3:12b',
      'verdict': 'FIX',
      'reviewStatus': 'OPEN',
      'score': 0.4,
      'scores': {'SINGLE_ITEM': 0.95, 'GENDER': 0.3, 'MYSTERY': 0.1},
      'thresholds': {'SINGLE_ITEM': 0.5, 'GENDER': 0.5},
      'suggestions': [
        {
          'attribute': 'GENDER',
          'current': 'Men',
          'suggested': 'Women',
          'confidence': 0.9,
          'currentProbability': 0.05,
          'differsFromCurrent': true,
          'top': [
            {'value': 'Women', 'probability': 0.9},
            {'value': 'Men', 'probability': 0.05},
          ],
        },
        {
          'attribute': 'SOMETHING_NEW',
          'suggested': 'x',
          'confidence': 0.9,
          'differsFromCurrent': true,
          'top': <Object?>[],
        },
      ],
      'appliedChanges': <Object?>[],
      'createdAt': '2026-12-06T12:00:00Z',
    };

    test('an audit maps with its product, scores and suggestions', () {
      final audit = api.CatalogAuditResponse.fromJson(auditJson()).toDomain();

      expect(audit.auditId, 'audit-1');
      expect(audit.verdict, AuditVerdict.fix);
      expect(audit.reviewStatus, AuditReviewStatus.open);
      expect(audit.open, isTrue);
      expect(audit.product.name, 'Navy shirt');
      expect(audit.product.role, AuditRole.top);
      expect(audit.product.imageUrl, Uri.parse('https://img.test/p1.jpg'));
      expect(audit.product.basePrice, 29.9);
      expect(audit.product.auditedAt, DateTime.utc(2026, 12, 6, 11));
      expect(audit.scores[AuditCheck.gender], 0.3);
      expect(audit.thresholds[AuditCheck.singleItem], 0.5);
    });

    test('checks and suggestions this app does not know are dropped', () {
      final audit = api.CatalogAuditResponse.fromJson(auditJson()).toDomain();

      expect(audit.scores.keys, [AuditCheck.singleItem, AuditCheck.gender]);
      expect(audit.suggestions, hasLength(1));
      final suggestion = audit.suggestions.single;
      expect(suggestion.attribute, AuditAttribute.gender);
      expect(suggestion.suggested, 'Women');
      expect(suggestion.confidence, 0.9);
      expect(suggestion.top.first.value, 'Women');
      expect(audit.lowChecks, [AuditCheck.gender]);
    });

    test('an unknown verdict maps to unknown', () {
      final audit = api.CatalogAuditResponse.fromJson({
        ...auditJson(),
        'verdict': 'MAYBE',
      }).toDomain();

      expect(audit.verdict, AuditVerdict.unknown);
    });

    test('a page of audits keeps its paging', () {
      final page = api.CatalogAuditPageResponse.fromJson({
        'items': [auditJson()],
        'page': 1,
        'size': 20,
        'totalElements': 25,
        'totalPages': 2,
      }).toDomain();

      expect(page.items, hasLength(1));
      expect(page.hasMore, isFalse);
      expect(page.totalElements, 25);
    });

    test('applied changes say which were picked by hand', () {
      final audit = api.CatalogAuditResponse.fromJson({
        ...auditJson(),
        'appliedChanges': [
          {'field': 'GENDER', 'source': 'MANUAL'},
          {'field': 'BASE_COLOUR', 'source': 'SUGGESTED'},
          {'field': 'USAGE', 'source': null},
        ],
      }).toDomain();

      expect(
        [for (final change in audit.appliedChanges) change.byHand],
        [true, false, false],
      );
    });

    test('a bulk retire job and its start request keep the maximum score', () {
      final job = api.AdminJobResponse.fromJson(
        jobJson(type: 'AUDIT_BULK_RETIRE', parameters: {'maxScore': 0.2}),
      ).toDomain();
      final request = const JobParameters(maxScore: 0.2)
          .toRequest(AdminJobKind.auditBulkRetire);

      expect(job.kind, AdminJobKind.auditBulkRetire);
      expect(job.parameters.maxScore, 0.2);
      expect(request.type, 'AUDIT_BULK_RETIRE');
      expect(request.maxScore, 0.2);
    });

    test('the bulk retire preview maps its count', () {
      final preview = api.BulkRetirePreviewResponse.fromJson({
        'maxScore': 0.2,
        'audits': 8,
      }).toDomain();

      expect(preview.maxScore, 0.2);
      expect(preview.audits, 8);
    });

    test('the bulk preview maps its counts', () {
      final preview = api.BulkApplyPreviewResponse.fromJson({
        'minConfidence': 0.9,
        'audits': 40,
        'changes': 55,
      }).toDomain();

      expect(preview.minConfidence, 0.9);
      expect(preview.audits, 40);
      expect(preview.changes, 55);
    });
  });
}
