import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/wear_profile_mode.dart';
import 'package:sewlect/features/admin/domain/enums/wear_source.dart';
import 'package:sewlect/features/admin/domain/models/wear_fact.dart';
import 'package:sewlect/l10n/app_localizations.dart';

/// Words for a piece's wear facts.
extension WearLabels on AppLocalizations {
  String wearAttributeLabel(WearAttribute attribute) => switch (attribute) {
    WearAttribute.warmth => adminWearWarmth,
    WearAttribute.formalityLevel => adminWearFormality,
    WearAttribute.tradition => adminWearTradition,
    WearAttribute.patternLevel => adminWearPattern,
    WearAttribute.layerType => adminWearLayer,
    WearAttribute.garmentLength => adminWearLength,
  };

  String wearProfileModeLabel(WearProfileMode mode) => switch (mode) {
    WearProfileMode.newPieces => wearModeNew,
    WearProfileMode.rulesOnly => wearModeRules,
    WearProfileMode.everything => wearModeAll,
  };

  /// What a mode does, under the control.
  String wearProfileModeNote(WearProfileMode mode) => switch (mode) {
    WearProfileMode.newPieces => wearModeNewNote,
    WearProfileMode.rulesOnly => wearModeRulesNote,
    WearProfileMode.everything => wearModeAllNote,
  };

  /// The words for a value as the server names it. A value this app doesn't
  /// know is shown as it came.
  String wearValueLabel(String value) => switch (value) {
    'LIGHT' => wearValueLight,
    'MEDIUM' => wearValueMedium,
    'HEAVY' => wearValueHeavy,
    'ANY' => wearValueAny,
    'ACTIVE' => wearValueActive,
    'CASUAL' => wearValueCasual,
    'SMART' => wearValueSmart,
    'FORMAL' => wearValueFormal,
    'WESTERN' => wearValueWestern,
    'ETHNIC' => wearValueEthnic,
    'UNIVERSAL' => wearValueUniversal,
    'PLAIN' => wearValuePlain,
    'SUBTLE' => wearValueSubtle,
    'BOLD' => wearValueBold,
    'UNDERLAYER' => wearValueUnderlayer,
    'COLLARED' => wearValueCollared,
    'BULKY' => wearValueBulky,
    'OPEN' => wearValueOpen,
    'VEST' => wearValueVest,
    'HOODED' => wearValueHooded,
    'COAT' => wearValueCoat,
    'SHORT' => wearValueShort,
    'KNEE' => wearValueKnee,
    'LONG' => wearValueLong,
    _ => value,
  };

  /// The small tag beside a fact: where its value came from. Null for a fact
  /// without a value.
  String? wearSourceTag(WearFact fact, {required bool pending}) {
    if (pending) {
      return wearSourceManual;
    }
    final percent = fact.confidence == null
        ? null
        : (fact.confidence! * 100).round();
    return switch (fact.source) {
      _ when fact.value == null => null,
      WearSource.rule => wearSourceRule,
      WearSource.keyword => wearSourceKeyword,
      WearSource.judge when percent != null => wearSourceJudge(percent),
      WearSource.judge => wearSourceJudgeBare,
      WearSource.manual => wearSourceManual,
      null => null,
    };
  }

  /// The same, as it is read after the fact's name.
  String? wearSourceSpoken(WearFact fact, {required bool pending}) {
    if (pending) {
      return wearSpokenPending;
    }
    final percent = fact.confidence == null
        ? null
        : (fact.confidence! * 100).round();
    return switch (fact.source) {
      _ when fact.value == null => null,
      WearSource.rule => wearSpokenRule,
      WearSource.keyword => wearSpokenKeyword,
      WearSource.judge when percent != null => wearSpokenJudge(percent),
      WearSource.judge => wearSpokenJudgeBare,
      WearSource.manual => wearSpokenManual,
      null => null,
    };
  }
}
