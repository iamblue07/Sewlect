import 'package:freezed_annotation/freezed_annotation.dart';

part 'alternative.freezed.dart';

@freezed
abstract class Alternative with _$Alternative {
  const factory({
    required String productId,
    required double basePrice,
    String? productName,
    Uri? imageUrl,
  }) = _Alternative;
}
