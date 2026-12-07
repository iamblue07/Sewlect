import 'package:sewlect/features/admin/domain/models/admin_overview.dart';

abstract interface class AdminOverviewRepository {
  Future<AdminOverview> overview();
}
