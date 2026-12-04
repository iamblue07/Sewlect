// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $launchRoute,
  $signInRoute,
  $createAccountRoute,
  $onboardingRoute,
  $onboardingProfileRoute,
  $onboardingStyleRoute,
  $outfitRoute,
  $outfitAdjustRoute,
  $appShellRoute,
];

RouteBase get $launchRoute => GoRouteData.$route(
  path: '/launch',
  hasOverriddenOnExit: false,
  factory: $LaunchRoute._fromState,
);

mixin $LaunchRoute on GoRouteData {
  static LaunchRoute _fromState(GoRouterState state) => const LaunchRoute();

  @override
  String get location => GoRouteData.$location('/launch');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/sign-in',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/sign-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $createAccountRoute => GoRouteData.$route(
  path: '/create-account',
  hasOverriddenOnExit: false,
  factory: $CreateAccountRoute._fromState,
);

mixin $CreateAccountRoute on GoRouteData {
  static CreateAccountRoute _fromState(GoRouterState state) =>
      const CreateAccountRoute();

  @override
  String get location => GoRouteData.$location('/create-account');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRoute => GoRouteData.$route(
  path: '/onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRoute._fromState,
);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) =>
      const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingProfileRoute => GoRouteData.$route(
  path: '/onboarding/profile',
  hasOverriddenOnExit: false,
  factory: $OnboardingProfileRoute._fromState,
);

mixin $OnboardingProfileRoute on GoRouteData {
  static OnboardingProfileRoute _fromState(GoRouterState state) =>
      const OnboardingProfileRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingStyleRoute => GoRouteData.$route(
  path: '/onboarding/style',
  hasOverriddenOnExit: false,
  factory: $OnboardingStyleRoute._fromState,
);

mixin $OnboardingStyleRoute on GoRouteData {
  static OnboardingStyleRoute _fromState(GoRouterState state) =>
      const OnboardingStyleRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/style');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $outfitRoute => GoRouteData.$route(
  path: '/o/:outfitId',
  hasOverriddenOnExit: false,
  factory: $OutfitRoute._fromState,
);

mixin $OutfitRoute on GoRouteData {
  static OutfitRoute _fromState(GoRouterState state) => OutfitRoute(
    state.pathParameters['outfitId']!,
    $extra: state.extra as Outfit?,
  );

  OutfitRoute get _self => this as OutfitRoute;

  @override
  String get location =>
      GoRouteData.$location('/o/${Uri.encodeComponent(_self.outfitId)}');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $outfitAdjustRoute => GoRouteData.$route(
  path: '/o/:outfitId/adjust',
  hasOverriddenOnExit: false,
  factory: $OutfitAdjustRoute._fromState,
);

mixin $OutfitAdjustRoute on GoRouteData {
  static OutfitAdjustRoute _fromState(GoRouterState state) => OutfitAdjustRoute(
    state.pathParameters['outfitId']!,
    $extra: state.extra as Outfit?,
  );

  OutfitAdjustRoute get _self => this as OutfitAdjustRoute;

  @override
  String get location =>
      GoRouteData.$location('/o/${Uri.encodeComponent(_self.outfitId)}/adjust');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/feed',
          hasOverriddenOnExit: false,
          factory: $FeedRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/stylist',
          hasOverriddenOnExit: false,
          factory: $StylistRoute._fromState,
        ),
        GoRouteData.$route(
          path: '/stylist/history',
          hasOverriddenOnExit: false,
          factory: $StylistHistoryRoute._fromState,
        ),
        GoRouteData.$route(
          path: '/stylist/c/:conversationId',
          hasOverriddenOnExit: false,
          factory: $StylistChatRoute._fromState,
        ),
        GoRouteData.$route(
          path: '/stylist/c/:conversationId/results',
          hasOverriddenOnExit: false,
          factory: $StylistResultsRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/saved',
          hasOverriddenOnExit: false,
          factory: $SavedRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $FeedRoute on GoRouteData {
  static FeedRoute _fromState(GoRouterState state) => const FeedRoute();

  @override
  String get location => GoRouteData.$location('/feed');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StylistRoute on GoRouteData {
  static StylistRoute _fromState(GoRouterState state) => StylistRoute(
    fresh:
        _$convertMapValue(
          'fresh',
          state.uri.queryParameters,
          _$boolConverter,
        ) ??
        false,
    draft: state.uri.queryParameters['draft'],
  );

  StylistRoute get _self => this as StylistRoute;

  @override
  String get location => GoRouteData.$location(
    '/stylist',
    queryParams: {
      if (_self.fresh != false) 'fresh': _self.fresh.toString(),
      if (_self.draft != null) 'draft': _self.draft,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StylistHistoryRoute on GoRouteData {
  static StylistHistoryRoute _fromState(GoRouterState state) =>
      const StylistHistoryRoute();

  @override
  String get location => GoRouteData.$location('/stylist/history');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StylistChatRoute on GoRouteData {
  static StylistChatRoute _fromState(GoRouterState state) =>
      StylistChatRoute(state.pathParameters['conversationId']!);

  StylistChatRoute get _self => this as StylistChatRoute;

  @override
  String get location => GoRouteData.$location(
    '/stylist/c/${Uri.encodeComponent(_self.conversationId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $StylistResultsRoute on GoRouteData {
  static StylistResultsRoute _fromState(GoRouterState state) =>
      StylistResultsRoute(state.pathParameters['conversationId']!);

  StylistResultsRoute get _self => this as StylistResultsRoute;

  @override
  String get location => GoRouteData.$location(
    '/stylist/c/${Uri.encodeComponent(_self.conversationId)}/results',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SavedRoute on GoRouteData {
  static SavedRoute _fromState(GoRouterState state) => const SavedRoute();

  @override
  String get location => GoRouteData.$location('/saved');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}
