import 'package:sewlect/l10n/app_localizations.dart';

/// Short facts on one line, apart by the translated separator. Missing and
/// empty ones are left out.
String joinParts(AppLocalizations l10n, Iterable<String?> parts) => [
  for (final part in parts)
    if (part != null && part.isNotEmpty) part,
].join(l10n.listSeparator);
