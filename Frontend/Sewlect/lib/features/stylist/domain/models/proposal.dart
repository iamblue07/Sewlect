import 'package:freezed_annotation/freezed_annotation.dart';

part 'proposal.freezed.dart';

@freezed
abstract class Proposal with _$Proposal {
  const factory({required String title, required String summary}) = _Proposal;
}
