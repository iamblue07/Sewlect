import 'package:freezed_annotation/freezed_annotation.dart';

part 'avatar.freezed.dart';

@freezed
abstract class Avatar with _$Avatar {
  const factory({required Uri url, required DateTime updatedAt}) = _Avatar;
}
