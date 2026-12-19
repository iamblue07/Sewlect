import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_audit_repository.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_jobs_repository.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_models_repository.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_overview_repository.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_users_repository.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_wear_facts_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_audit_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_jobs_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_models_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_overview_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_users_repository.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_wear_facts_repository.dart';

part 'admin_repository_providers.g.dart';

@Riverpod(keepAlive: true)
AdminOverviewRepository adminOverviewRepository(Ref ref) =>
    ApiAdminOverviewRepository(
      client: ref.watch(sewlectApiProvider).adminOverview,
    );

@Riverpod(keepAlive: true)
AdminJobsRepository adminJobsRepository(Ref ref) =>
    ApiAdminJobsRepository(client: ref.watch(sewlectApiProvider).adminJobs);

@Riverpod(keepAlive: true)
AdminModelsRepository adminModelsRepository(Ref ref) =>
    ApiAdminModelsRepository(client: ref.watch(sewlectApiProvider).adminModels);

@Riverpod(keepAlive: true)
AdminAuditRepository adminAuditRepository(Ref ref) => ApiAdminAuditRepository(
  client: ref.watch(sewlectApiProvider).adminCatalogAudit,
);

@Riverpod(keepAlive: true)
AdminUsersRepository adminUsersRepository(Ref ref) =>
    ApiAdminUsersRepository(client: ref.watch(sewlectApiProvider).adminUsers);

@Riverpod(keepAlive: true)
AdminWearFactsRepository adminWearFactsRepository(Ref ref) =>
    ApiAdminWearFactsRepository(
      client: ref.watch(sewlectApiProvider).adminWearFacts,
    );
