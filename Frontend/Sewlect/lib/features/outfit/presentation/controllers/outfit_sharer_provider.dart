import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_sharer.dart';

part 'outfit_sharer_provider.g.dart';

@Riverpod(keepAlive: true)
OutfitSharer outfitSharer(Ref ref) => OutfitSharer(
  sheet: ref.watch(shareSheetProvider),
  shareBaseUrl: ref.watch(appEnvironmentProvider).shareBaseUrl,
  toasts: ref.watch(toastControllerProvider.notifier),
);
