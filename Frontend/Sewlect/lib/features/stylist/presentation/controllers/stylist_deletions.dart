import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stylist_deletions.g.dart';

@Riverpod(keepAlive: true)
class StylistDeletions extends _$StylistDeletions {
  @override
  Set<String> build() => const {};

  void add(String conversationId) {
    state = {...state, conversationId};
  }

  void remove(String conversationId) {
    state = {...state}..remove(conversationId);
  }
}
