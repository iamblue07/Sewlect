import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'building_feed_styles.g.dart';

@Riverpod(retry: noAutomaticRetry)
Future<List<String>> buildingFeedStyles(Ref ref) async {
  try {
    final profile = await ref.watch(profileRepositoryProvider).getProfile();
    return [for (final tag in profile.styleTags) tag.name];
  } on AppFailure {
    return const [];
  }
}
