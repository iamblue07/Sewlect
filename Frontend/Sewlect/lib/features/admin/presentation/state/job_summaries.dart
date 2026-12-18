import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/l10n/app_localizations.dart';

/// The numbers a finished job leaves behind, in words.
abstract final class JobSummaries {
  /// The outfit facts, in the order the job summary lists them.
  static const wearAttributes = [
    'warmth',
    'formalityLevel',
    'tradition',
    'patternLevel',
    'layerType',
    'garmentLength',
  ];

  static int _of(AdminJob job, String key) => job.summary[key] ?? 0;

  /// What the pin repair did, or would do with a dry run.
  static String pinRepair(AppLocalizations l10n, AdminJob job) {
    final line = l10n.adminPinRepairSummary(
      _of(job, 'productsRestored'),
      _of(job, 'appliedRowsTrimmed') + _of(job, 'appliedRowsDismissed'),
      _of(job, 'openRowsTrimmed') + _of(job, 'openRowsDismissed'),
    );
    return job.parameters.dryRun ?? false
        ? l10n.adminSummaryDryRun(line)
        : line;
  }

  static String wearProfile(AppLocalizations l10n, AdminJob job) =>
      l10n.adminWearSummary(_of(job, 'profiled'), _of(job, 'judgeCalls'));

  /// One line per fact, or none when the job has no counts for it.
  static List<String> wearSources(AppLocalizations l10n, AdminJob job) => [
    for (final attribute in wearAttributes)
      if ([
        'rule',
        'keyword',
        'judge',
      ].any((source) => _of(job, 'bySource.$attribute.$source') > 0))
        l10n.adminWearSources(
          _attributeLabel(l10n, attribute),
          _of(job, 'bySource.$attribute.rule'),
          _of(job, 'bySource.$attribute.keyword'),
          _of(job, 'bySource.$attribute.judge'),
        ),
  ];

  static String _attributeLabel(AppLocalizations l10n, String attribute) =>
      switch (attribute) {
        'warmth' => l10n.adminWearWarmth,
        'formalityLevel' => l10n.adminWearFormality,
        'tradition' => l10n.adminWearTradition,
        'patternLevel' => l10n.adminWearPattern,
        'layerType' => l10n.adminWearLayer,
        _ => l10n.adminWearLength,
      };
}
