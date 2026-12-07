import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/router/app_routes.dart';

class _Context extends Fake implements BuildContext;

class _State extends Fake implements GoRouterState;

void main() {
  test('a link to the removed Models page lands on the console', () {
    expect(const AdminModelsRoute().redirect(_Context(), _State()), '/admin');
  });

  test('there is no all-jobs page', () {
    expect(const AdminJobsRoute().redirect(_Context(), _State()), '/admin');
    expect(
      const AdminJobsRoute(types: 'CATALOG_AUDIT')
          .redirect(_Context(), _State()),
      isNull,
    );
  });
}
