import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/share/share_plus_share_sheet.dart';
import 'package:sewlect/core/share/share_sheet.dart';

part 'share_sheet_provider.g.dart';

@Riverpod(keepAlive: true)
ShareSheet shareSheet(Ref ref) => SharePlusShareSheet();
