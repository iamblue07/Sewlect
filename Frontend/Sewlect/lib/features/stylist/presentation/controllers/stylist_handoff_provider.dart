import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_handoff.dart';

part 'stylist_handoff_provider.g.dart';

@Riverpod(keepAlive: true)
StylistHandoff stylistHandoff(Ref ref) => StylistHandoff();
