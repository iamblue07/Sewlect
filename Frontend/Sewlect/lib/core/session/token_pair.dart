import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_pair.freezed.dart';

@freezed
abstract class TokenPair with _$TokenPair {
  const factory({
    required String accessToken,
    required String refreshToken,
    required DateTime accessExpiresAt,
  }) = _TokenPair;

  factory received({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
  }) => TokenPair(
    accessToken: accessToken,
    refreshToken: refreshToken,
    accessExpiresAt: clock.now().toUtc().add(Duration(seconds: expiresIn)),
  );

  const new _();

  bool isAccessValidAt(DateTime instant, {required Duration margin}) =>
      instant.add(margin).isBefore(accessExpiresAt);

  @override
  String toString() =>
      'TokenPair(accessToken: ***, refreshToken: ***, '
      'accessExpiresAt: $accessExpiresAt)';
}
