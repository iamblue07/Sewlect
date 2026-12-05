import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:sewlect/app/router/pending_link.dart';

class OutfitLinkObserver with WidgetsBindingObserver {
  new({required this.router, required this.pending, required this.isReady});

  final GoRouter router;
  final PendingLink pending;
  final bool Function() isReady;

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    final location = routeInformation.uri.path;
    if (!PendingLink.isOutfit(location)) {
      return SynchronousFuture(false);
    }
    if (!isReady()) {
      pending.remember(location);
    } else if (router.state.uri.path != location) {
      unawaited(router.push(location));
    }
    return SynchronousFuture(true);
  }
}
