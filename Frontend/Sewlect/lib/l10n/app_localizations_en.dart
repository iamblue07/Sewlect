// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sewlect';

  @override
  String get navFeed => 'Feed';

  @override
  String get navStylist => 'Stylist';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get feedTitle => 'For you';

  @override
  String get feedBuildingTitle => 'Building your feed';

  @override
  String get feedListLabel => 'Your feed';

  @override
  String get feedRebuildAction => 'Rebuild your feed';

  @override
  String get feedBuildingLine => 'Matching pieces to your styles';

  @override
  String get feedEmpty => 'Nothing on the rack just yet. Give it another go.';

  @override
  String get feedLike => 'Like';

  @override
  String get feedUnlike => 'Unlike';

  @override
  String get feedSave => 'Save';

  @override
  String get feedUnsave => 'Remove from saved';

  @override
  String feedMatchCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return 'match · $_temp0';
  }

  @override
  String feedPiecesCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String feedCardSummary(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return 'Outfit, $_temp0, $price';
  }

  @override
  String feedCardSummaryMatch(int count, String price, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return 'Outfit, $_temp0, $price, $percent% match';
  }

  @override
  String get feedImageUnavailable => 'Image unavailable';

  @override
  String get feedSearchHint => 'Describe an outfit';

  @override
  String get feedSearchHintSomeoneElse => 'Who\'s it for, and the budget?';

  @override
  String get feedSearchField => 'Search outfits';

  @override
  String get feedSearchBackToFeed => 'Back to your feed';

  @override
  String get feedSearchForMe => 'For me';

  @override
  String get feedSearchForSomeoneElse => 'For someone else';

  @override
  String get feedSearchForYou => 'For you';

  @override
  String feedSearchOutfitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outfits',
      one: '1 outfit',
    );
    return '$_temp0';
  }

  @override
  String get feedSearchFallback =>
      'Couldn\'t match that exactly. Here are some looks to start from.';

  @override
  String get feedSearching => 'Searching outfits';

  @override
  String get feedSearchStageReading => 'Reading your description';

  @override
  String get feedSearchStageFinding => 'Finding pieces';

  @override
  String get feedSearchStageComposing => 'Putting outfits together';

  @override
  String get feedSearchRateLimited =>
      'You\'ve searched a lot this hour. Try again later.';

  @override
  String get feedSearchFailed => 'The search didn\'t work this time.';

  @override
  String get feedSearchNoMatches =>
      'Nothing matched that. Try describing it differently.';

  @override
  String get outfitTitle => 'Outfit';

  @override
  String get outfitBack => 'Back';

  @override
  String get outfitRoleOuterwear => 'Outerwear';

  @override
  String get outfitRoleTop => 'Top';

  @override
  String get outfitRoleFullBody => 'Dress';

  @override
  String get outfitRoleBottom => 'Bottom';

  @override
  String get outfitRoleFootwear => 'Shoes';

  @override
  String get outfitRoleAccessory => 'Accessory';

  @override
  String get outfitOnLook => 'On look';

  @override
  String get outfitSeeMore => 'See more';

  @override
  String get outfitSeeingMore => 'Loading';

  @override
  String get outfitAddOuterwear => 'Add outerwear';

  @override
  String get outfitAddAccessory => 'Add accessory';

  @override
  String get outfitAiBubble => 'AI';

  @override
  String get outfitRefineWithAi => 'Refine with AI';

  @override
  String outfitMenuTitle(String role) {
    return 'Change the $role';
  }

  @override
  String get outfitRefineDescribe => 'Describe it…';

  @override
  String get outfitRefineSend => 'Refine';

  @override
  String outfitRefinementLabel(String label) {
    return '“$label”';
  }

  @override
  String outfitRefinementClear(String label) {
    return 'Clear refinement: $label';
  }

  @override
  String get outfitRefineNothing => 'Nothing matched, try other words';

  @override
  String get outfitRefining => 'Finding new pieces';

  @override
  String get outfitRefineFailed => 'Couldn\'t refine this piece. Try again.';

  @override
  String get outfitQuickMoreFormal => 'More formal';

  @override
  String get outfitQuickMoreCasual => 'More casual';

  @override
  String get outfitQuickDarker => 'Darker';

  @override
  String get outfitQuickLighter => 'Lighter';

  @override
  String get outfitQuickWarmer => 'Warmer';

  @override
  String get outfitQuickLongSleeves => 'Long sleeves';

  @override
  String get outfitQuickLonger => 'Longer';

  @override
  String get outfitQuickShorter => 'Shorter';

  @override
  String get outfitQuickWiderLeg => 'Wider leg';

  @override
  String get outfitQuickSlimmer => 'Slimmer';

  @override
  String get outfitQuickDressier => 'Dressier';

  @override
  String get outfitQuickSneakers => 'Sneakers';

  @override
  String get outfitQuickBoots => 'Boots';

  @override
  String get outfitQuickSmaller => 'Smaller';

  @override
  String get outfitQuickCheaper => 'Cheaper';

  @override
  String outfitLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String outfitPieceLabel(String name, String price) {
    return '$name, $price';
  }

  @override
  String outfitCurrentPieceLabel(String name, String price) {
    return '$name, on the look, $price';
  }

  @override
  String get outfitUnnamedPiece => 'Piece';

  @override
  String get outfitRailsFailed => 'Couldn\'t load the alternatives.';

  @override
  String get outfitSwapIn => 'Swap in';

  @override
  String get outfitSwappingIn => 'Swapping in';

  @override
  String get outfitAddToOutfit => 'Add to outfit';

  @override
  String get outfitAdding => 'Adding';

  @override
  String get outfitRemoveFromOutfit => 'Remove from outfit';

  @override
  String get outfitRemoving => 'Removing';

  @override
  String get outfitUpdated => 'Outfit updated';

  @override
  String get outfitUndo => 'Undo';

  @override
  String get pieceAttributeType => 'Type';

  @override
  String get pieceAttributeColours => 'Colours';

  @override
  String get pieceAttributeFit => 'Fit';

  @override
  String get pieceAttributeSilhouette => 'Silhouette';

  @override
  String get pieceAttributePattern => 'Pattern';

  @override
  String get pieceAttributeMaterial => 'Material';

  @override
  String get pieceAttributeFormality => 'Formality';

  @override
  String get pieceAttributeOccasion => 'Occasion';

  @override
  String get pieceAttributeSeason => 'Season';

  @override
  String get pieceAttributeStyles => 'Styles';

  @override
  String get stylistTitle => 'Stylist';

  @override
  String get savedTitle => 'Saved';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outfits',
      one: '1 outfit',
    );
    return '$_temp0';
  }

  @override
  String get savedSegmentSaved => 'Saved';

  @override
  String get savedSegmentLiked => 'Liked';

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyMessage =>
      'Save an outfit and it will wait for you here.';

  @override
  String get likedEmptyTitle => 'No likes yet';

  @override
  String get likedEmptyMessage => 'Like an outfit and you\'ll find it here.';

  @override
  String get savedBrowseFeed => 'Browse the feed';

  @override
  String get savedLoadMoreFailed => 'Couldn\'t load more';

  @override
  String savedTileLabel(String price) {
    return 'Outfit, $price';
  }

  @override
  String get outfitShare => 'Share outfit';

  @override
  String outfitShareText(String link) {
    return 'Have a look at this outfit on Sewlect: $link';
  }

  @override
  String get outfitShareSubject => 'An outfit on Sewlect';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSaving => 'Saving';

  @override
  String get onboardingLoading => 'Loading';

  @override
  String get onboardingProfileTitle => 'Complete your profile';

  @override
  String get onboardingProfileLead =>
      'Tell us about yourself, then choose who models your try-ons.';

  @override
  String get onboardingCatalogRequired =>
      'Choose a catalog. You can\'t change it later.';

  @override
  String get onboardingCatalogHeading => 'Catalog';

  @override
  String get onboardingCatalogExplanation =>
      'This chooses which pieces you see.';

  @override
  String get onboardingSexFemale => 'Women\'s';

  @override
  String get onboardingSexMale => 'Men\'s';

  @override
  String get onboardingSexOther => 'Everything';

  @override
  String get onboardingCatalogWriteOnce =>
      'You can\'t change your catalog later.';

  @override
  String get onboardingLocked => 'Locked';

  @override
  String get onboardingPhotoHeading => 'Your try-on model';

  @override
  String get onboardingPhotoExplanation =>
      'Pick who wears the outfits in your try-ons.';

  @override
  String get onboardingPhotoNeedsCatalog =>
      'Choose your catalog to see the models.';

  @override
  String get onboardingPhotoRequired =>
      'Pick a model or upload a photo of yourself.';

  @override
  String get onboardingOwnPhotoLabel => 'Your photo';

  @override
  String get onboardingUploadHeading => 'Would you like to be the model?';

  @override
  String get onboardingUploadLead =>
      'Upload a full-body photo of yourself. For the best try-ons:';

  @override
  String get onboardingPreparingPhoto => 'Preparing your photo';

  @override
  String onboardingModelLabel(int number, int count) {
    return 'Model $number of $count';
  }

  @override
  String get onboardingPhotoUnreadable =>
      'We couldn\'t use that photo. Try another one.';

  @override
  String get onboardingGuidanceFullBody => 'Your full body, head to toe';

  @override
  String get onboardingGuidanceFacing => 'Facing the camera';

  @override
  String get onboardingGuidanceBackground => 'A plain background';

  @override
  String get onboardingGuidanceClothes => 'Fitted clothes';

  @override
  String get onboardingGuidanceLight => 'Good light';

  @override
  String get onboardingChooseFromGallery => 'Choose from gallery';

  @override
  String get onboardingTakePhoto => 'Take a photo';

  @override
  String get onboardingAboutTitle => 'About you';

  @override
  String get onboardingNameLabel => 'Name';

  @override
  String get onboardingBirthDateLabel => 'Birth date';

  @override
  String get onboardingBirthDateHint => 'DD/MM/YYYY';

  @override
  String get onboardingHeightLabel => 'Height (cm)';

  @override
  String get onboardingWeightLabel => 'Weight (kg)';

  @override
  String get onboardingFootLengthLabel => 'Foot length (cm)';

  @override
  String get onboardingOptional => 'Optional';

  @override
  String get onboardingNameEmpty => 'Enter your name.';

  @override
  String onboardingNameTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get onboardingBirthDateEmpty => 'Enter your birth date.';

  @override
  String get onboardingBirthDateInvalid => 'Use the format DD/MM/YYYY.';

  @override
  String get onboardingBirthDateImpossible => 'That date doesn\'t exist.';

  @override
  String get onboardingBirthDateNotInPast =>
      'Your birth date must be in the past.';

  @override
  String get onboardingMeasurementInvalid => 'Enter a number.';

  @override
  String get onboardingMeasurementTooPrecise => 'Use at most one decimal.';

  @override
  String onboardingMeasurementOutOfRange(int max) {
    return 'Enter a value above 0 and up to $max.';
  }

  @override
  String get onboardingStyleTitle => 'Style and budget';

  @override
  String get onboardingStyleLead =>
      'Your feed uses both. Change them anytime in your profile.';

  @override
  String get onboardingBudgetHeading => 'Budget per outfit';

  @override
  String get onboardingNoLimit => 'No limit';

  @override
  String onboardingEuroAmount(int amount) {
    return '€$amount';
  }

  @override
  String onboardingPieceCap(int amount) {
    return 'Pieces up to €$amount each';
  }

  @override
  String get onboardingStylesHeading => 'Styles you wear';

  @override
  String onboardingStylesPicked(int count) {
    return '$count picked';
  }

  @override
  String get onboardingStylesRequired => 'Pick at least one style.';

  @override
  String get toastDetails => 'Details';

  @override
  String get toastHideDetails => 'Hide';

  @override
  String get toastCopy => 'Copy';

  @override
  String get toastCopied => 'Copied';

  @override
  String toastReference(String correlationId) {
    return 'Reference $correlationId';
  }

  @override
  String get failureValidation =>
      'Some details need another look. Check them and try again.';

  @override
  String get failureUnauthenticated =>
      'Your session has ended. Sign in again to continue.';

  @override
  String get failureForbidden => 'You don\'t have access to this.';

  @override
  String get failureNotFound =>
      'We couldn\'t find that. It may have been removed.';

  @override
  String get failureConflict =>
      'Something changed in the meantime. Refresh and try again.';

  @override
  String get failureContentBlocked =>
      'That message can\'t be sent. Try putting it another way.';

  @override
  String get failureRateLimited =>
      'You\'ve reached the limit for now. Try again later.';

  @override
  String get failureUpstream => 'A thread snagged on our side. Try again.';

  @override
  String get failureUnavailable =>
      'We\'re busy right now. Try again in a moment.';

  @override
  String get failureNetwork =>
      'We couldn\'t reach Sewlect. Check your connection and try again.';

  @override
  String get failureTimedOut =>
      'This is taking longer than expected. Check back in a little while.';

  @override
  String get failureUnexpected => 'Something came loose. Try again.';

  @override
  String get sessionExpiredToast => 'You were signed out. Sign in again.';

  @override
  String get failureRetry => 'Try again';

  @override
  String get failureRetrying => 'Loading';

  @override
  String get launchRetry => 'Try again';

  @override
  String get launchRetrying => 'Trying again';

  @override
  String get authTagline => 'Real pieces, cut and matched to you.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSigningIn => 'Signing in';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authCreatingAccount => 'Creating your account';

  @override
  String get authToCreateAccount => 'Create an account';

  @override
  String get authToSignIn => 'I already have an account';

  @override
  String get authSignInInstead => 'Sign in instead';

  @override
  String get authEmailEmpty => 'Enter your email.';

  @override
  String get authEmailInvalid =>
      'Enter a full email address, like name@example.com.';

  @override
  String get authPasswordTooShort => 'Use at least 8 characters.';

  @override
  String get authPasswordTooLong =>
      'That password is too long. Use a shorter one.';

  @override
  String get authEmailTaken => 'This email already has an account.';

  @override
  String get authWrongCredentials =>
      'That email and password don\'t match. Try again.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get tryonTryItOn => 'Try it on';

  @override
  String get tryonAdjust => 'Adjust';

  @override
  String tryonRenderingPercent(int percent) {
    return 'Rendering · $percent %';
  }

  @override
  String get tryonViewResults => 'View results';

  @override
  String get tryonChecking => 'Checking for a try-on';

  @override
  String get tryonSheetLabel => 'Virtual try-on';

  @override
  String get tryonIntro =>
      'We\'ll dress your photo in this outfit, one piece at a time. It takes a few minutes; you can close this and keep browsing.';

  @override
  String tryonQuotaLeft(int remaining, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining of $limit try-ons left this hour',
      one: '1 of $limit try-ons left this hour',
    );
    return '$_temp0';
  }

  @override
  String get tryonQuotaUsedUp => 'You\'ve used all your try-ons for this hour.';

  @override
  String tryonQuotaUsedUpUntil(String time) {
    return 'You\'ve used this hour\'s try-ons. More at $time.';
  }

  @override
  String get tryonStart => 'Start try-on';

  @override
  String get tryonStarting => 'Starting';

  @override
  String get tryonRenderingHint =>
      'This takes a few minutes. You can close this; we\'ll keep going.';

  @override
  String get tryonClose => 'Close';

  @override
  String get tryonDone => 'Your try-on is ready.';

  @override
  String get tryonResultLabel => 'You wearing this outfit';

  @override
  String get tryonPhotoLabel => 'Your front photo';

  @override
  String get tryonHoldToCompare => 'Hold to compare';

  @override
  String get tryonImageFailed => 'The picture couldn\'t be loaded.';

  @override
  String get tryonSave => 'Save image';

  @override
  String get tryonSaving => 'Saving';

  @override
  String get tryonSaved => 'Saved to your gallery';

  @override
  String get tryonSaveFailed =>
      'Couldn\'t save the image. Check that Sewlect may add photos, then try again.';

  @override
  String get tryonShare => 'Share';

  @override
  String get tryonSharing => 'Preparing to share';

  @override
  String get tryonRedo => 'Redo';

  @override
  String get tryonRedoConfirm =>
      'Redo this try-on? It uses one of your try-ons.';

  @override
  String tryonRedoConfirmCount(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Redo uses one of your $remaining try-ons left this hour.',
      one: 'Redo uses your last try-on left this hour.',
    );
    return '$_temp0';
  }

  @override
  String get tryonCancel => 'Cancel';

  @override
  String get tryonFailed => 'That try-on didn\'t work out.';

  @override
  String get tryonTryAgain => 'Try again';

  @override
  String get tryonPollFailed => 'Can\'t check on your try-on right now.';

  @override
  String get lookPiecesTitle => 'The pieces';

  @override
  String lookPiecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get lookTitle => 'The look';

  @override
  String get lookPalette => 'Palette';

  @override
  String get lookFabrics => 'Fabrics';

  @override
  String get lookWearItFor => 'Wear it for';

  @override
  String get lookSeason => 'Season';

  @override
  String get lookDressCode => 'Dress code';

  @override
  String get lookStyle => 'Style';

  @override
  String get lookMatchesStyles => 'Matches your styles';

  @override
  String lookBudgetUnder(String amount, String budget) {
    return '$amount under your $budget budget';
  }

  @override
  String get lookBudgetOn => 'Right on your budget';

  @override
  String lookBudgetOver(String amount, String budget) {
    return '$amount over your $budget budget';
  }

  @override
  String get lookHeroPieces => 'Pieces';

  @override
  String get lookHeroOnYou => 'On you';

  @override
  String lookPriceBreakdown(String parts, String total) {
    return 'Price breakdown: $parts, total $total';
  }

  @override
  String get stylistHistory => 'Chat history';

  @override
  String get stylistNewChat => 'New chat';

  @override
  String get stylistBack => 'Back';

  @override
  String get stylistGreeting =>
      'Tell me the occasion. I\'ll ask a couple of questions, then find outfits that fit.';

  @override
  String get stylistStarterWedding => 'An outfit for a summer wedding';

  @override
  String get stylistStarterOffice => 'Smart casual for the office';

  @override
  String get stylistStarterWeekend => 'A weekend look under €100';

  @override
  String get stylistStarterGraduation => 'Something for a graduation';

  @override
  String get stylistComposerHint => 'Message your stylist…';

  @override
  String get stylistFieldLabel => 'Message';

  @override
  String get stylistSend => 'Send message';

  @override
  String get stylistSending => 'Sending';

  @override
  String get stylistThinking => 'Stylist is typing';

  @override
  String get stylistThreadLabel => 'Conversation with your stylist';

  @override
  String get stylistNotSent => 'Not sent.';

  @override
  String get stylistBlocked => 'I can only help with outfits. Try rephrasing.';

  @override
  String get stylistLimit =>
      'You\'ve reached the stylist\'s limit for now. Try again later.';

  @override
  String get stylistDailyChats =>
      'You\'ve started a lot of chats today. Come back tomorrow.';

  @override
  String get stylistPaused =>
      'Chat is paused after several off-topic or blocked messages.';

  @override
  String stylistPausedCountdown(String time) {
    return 'You can chat again in $time';
  }

  @override
  String get stylistMakePlan => 'Make the plan';

  @override
  String stylistTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages left in this chat',
      one: '1 message left in this chat',
    );
    return '$_temp0';
  }

  @override
  String get stylistNoTurnsLeft =>
      'No messages left. Find outfits with the plan above.';

  @override
  String get stylistClosed => 'This chat is closed. Start a new one with +.';

  @override
  String get stylistPlanOverline => 'Search plan';

  @override
  String get stylistFindOutfits => 'Find outfits';

  @override
  String get stylistKeepTalking => 'Keep talking';

  @override
  String get stylistConfirming => 'Starting the search';

  @override
  String get stylistPlanConfirmed => 'Confirmed';

  @override
  String get stylistPlanReplaced => 'Replaced by a newer plan';

  @override
  String get stylistPlanOutdated => 'The chat has moved on';

  @override
  String get stylistSearching =>
      'Finding outfits… You can leave; they\'ll be here.';

  @override
  String get stylistResultsReady => 'Your outfits are ready';

  @override
  String get stylistResultsLoading => 'Getting your outfits…';

  @override
  String stylistViewOutfits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View $count outfits',
      one: 'View 1 outfit',
    );
    return '$_temp0';
  }

  @override
  String get stylistSearchFailed => 'That search didn\'t work out.';

  @override
  String get stylistStartNewChat => 'Start a new chat';

  @override
  String get stylistSearchSlow => 'This search is taking longer than usual.';

  @override
  String get stylistCheckAgain => 'Check again';

  @override
  String get stylistResultsUnavailable => 'Couldn\'t load the outfits.';

  @override
  String get stylistNoMatches => 'No outfits matched this plan.';

  @override
  String get stylistNoMatchesTitle => 'Nothing matched';

  @override
  String get stylistResultsTitle => 'Your outfits';

  @override
  String get stylistForYou => 'For you';

  @override
  String get stylistForSomeoneElse => 'For someone else';

  @override
  String stylistOutfitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outfits',
      one: '1 outfit',
    );
    return '$_temp0';
  }

  @override
  String get stylistMore => 'More';

  @override
  String get stylistLess => 'Less';

  @override
  String get stylistHistoryTitle => 'Past chats';

  @override
  String get stylistUntitled => 'New chat';

  @override
  String get stylistStatusOpen => 'Open';

  @override
  String get stylistStatusSearching => 'Searching';

  @override
  String get stylistStatusDone => 'Done';

  @override
  String get stylistStatusFailed => 'Didn\'t work out';

  @override
  String get stylistToday => 'Today';

  @override
  String get stylistYesterday => 'Yesterday';

  @override
  String stylistDelete(String title) {
    return 'Delete chat: $title';
  }

  @override
  String get stylistDeleteConfirm => 'Delete this chat? Its results go too.';

  @override
  String get stylistDeleteAction => 'Delete';

  @override
  String get stylistDeleteKeep => 'Keep it';

  @override
  String get stylistDeleteBusy =>
      'This chat is still searching. Delete it when it\'s done.';

  @override
  String get stylistHistoryEmptyTitle => 'No chats yet';

  @override
  String get stylistHistoryEmpty =>
      'Your chats with the stylist will be kept here.';

  @override
  String get stylistStartChat => 'Start a chat';

  @override
  String get accountDeletedToast => 'Your account was deleted.';

  @override
  String get profileSettings => 'Settings';

  @override
  String get avatarEditLabel => 'Change profile picture';

  @override
  String get avatarSheetTitle => 'Profile picture';

  @override
  String get avatarTakePhoto => 'Take photo';

  @override
  String get avatarChoosePhoto => 'Choose photo';

  @override
  String get avatarRemove => 'Remove photo';

  @override
  String get avatarRemoveTitle => 'Remove your profile picture?';

  @override
  String get avatarRemoveConfirm => 'Remove';

  @override
  String get avatarUpdating => 'Updating profile picture';

  @override
  String get avatarUpdated => 'Profile picture updated';

  @override
  String get avatarRemoved => 'Profile picture removed';

  @override
  String get avatarCropTitle => 'Adjust your photo';

  @override
  String get avatarCropHint =>
      'Drag and pinch to place your face inside the circle.';

  @override
  String get avatarCropWindowLabel => 'Crop window';

  @override
  String get avatarCropZoomLabel => 'Zoom';

  @override
  String get avatarCropUse => 'Use photo';

  @override
  String get avatarCropCancel => 'Cancel';

  @override
  String get profileAddName => 'Add your name';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileBodyPhotos => 'Body photos';

  @override
  String get profileBodyPhotosSubtitle => 'Used only for try-on';

  @override
  String get profileFrontSlot => 'Front';

  @override
  String get profileBackSlot => 'Back';

  @override
  String get profileFrontCaption => 'Needed for try-on';

  @override
  String get profileBackCaption => 'Optional';

  @override
  String get profileAddBack => 'Add back';

  @override
  String get profileFrontPhotoLabel => 'Front photo';

  @override
  String get profileBackPhotoLabel => 'Back photo';

  @override
  String get profileUploadingPhoto => 'Uploading photo';

  @override
  String get profilePhotoUpdated => 'Photo updated';

  @override
  String get profileFrontWarning =>
      'Your past try-ons stay in your history, but outfits will need a new try-on.';

  @override
  String get profileReplace => 'Replace';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileDetailsHeading => 'Your details';

  @override
  String get profilePreferencesHeading => 'Preferences';

  @override
  String get profileDetailsTitle => 'Name and birth date';

  @override
  String get profileMeasurementsTitle => 'Measurements';

  @override
  String get profileBudgetTitle => 'Budget';

  @override
  String get profileStylesTitle => 'Styles';

  @override
  String get profileNotSet => 'Not set';

  @override
  String profileHeightValue(String value) {
    return '$value cm';
  }

  @override
  String profileWeightValue(String value) {
    return '$value kg';
  }

  @override
  String profileFootValue(String value) {
    return '$value cm foot';
  }

  @override
  String profileMoreStyles(int count) {
    return '+$count';
  }

  @override
  String get profileCatalogNote =>
      'Your catalog was set when you joined and can\'t be changed.';

  @override
  String get profileStylistChats => 'Your stylist chats';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaving => 'Saving';

  @override
  String get profileSaved => 'Saved';

  @override
  String get profileBack => 'Back';

  @override
  String get profileLoading => 'Loading';

  @override
  String get profileDiscardTitle => 'Discard changes?';

  @override
  String get profileDiscard => 'Discard';

  @override
  String get profileKeepEditing => 'Keep editing';

  @override
  String get tryonHistoryTitle => 'Your try-ons';

  @override
  String tryonHistoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count try-ons',
      one: '1 try-on',
    );
    return '$_temp0';
  }

  @override
  String get tryonSeeAll => 'See all';

  @override
  String get tryonHistoryEmptyTitle => 'No try-ons yet';

  @override
  String get tryonHistoryEmpty => 'Your try-ons will appear here.';

  @override
  String get tryonHistoryBrowse => 'Try an outfit on';

  @override
  String get tryonHistoryLoading => 'Loading your try-ons';

  @override
  String tryonFromDate(String date) {
    return 'Try-on from $date';
  }

  @override
  String get tryonViewerTitle => 'Try-on';

  @override
  String get tryonViewOutfit => 'View outfit';

  @override
  String get tryonNotFoundTitle => 'Try-on not found';

  @override
  String get tryonNotFound => 'It may no longer be available.';

  @override
  String get tryonBack => 'Back';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsBack => 'Back';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsChangingPassword => 'Changing password';

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsConfirmPassword => 'Confirm new password';

  @override
  String get settingsCurrentPasswordEmpty => 'Enter your current password.';

  @override
  String get settingsWrongCurrentPassword =>
      'That\'s not your current password.';

  @override
  String get settingsPasswordMismatch => 'The passwords don\'t match.';

  @override
  String get settingsPasswordUnchanged =>
      'Choose a password that differs from your current one.';

  @override
  String get settingsPasswordWarning =>
      'Changing your password signs you out on your other devices.';

  @override
  String get settingsPasswordChanged =>
      'Password changed. Other devices were signed out.';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutTitle => 'Sign out of Sewlect?';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleting => 'Deleting your account';

  @override
  String get settingsDeleteTitle => 'Delete your account?';

  @override
  String get settingsDeleteBody =>
      'This permanently deletes your profile, photos, try‑ons, saved outfits, stylist chats and history. It can\'t be undone.';

  @override
  String get settingsWrongPassword => 'That password isn\'t right.';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAppName => 'Sewlect';

  @override
  String get settingsSignedInAs => 'Signed in as';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get settingsSigningOut => 'Signing out';

  @override
  String get settingsDeleteHint => 'Want to leave Sewlect for good?';

  @override
  String get outfitPieceUnavailable => 'No longer available';

  @override
  String get settingsAdminSection => 'Admin';

  @override
  String get settingsAdminConsole => 'Admin console';

  @override
  String get adminBack => 'Back';

  @override
  String get adminConsoleTitle => 'Admin';

  @override
  String get adminLoading => 'Loading…';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminWorking => 'Working…';

  @override
  String get adminStarting => 'Starting…';

  @override
  String adminPercent(int percent) {
    return '$percent%';
  }

  @override
  String get adminLoadMore => 'Load more';

  @override
  String get adminUndo => 'Undo';

  @override
  String get adminUnavailable =>
      'The server is busy or this isn\'t set up on it. Try again in a moment.';

  @override
  String get adminConflict => 'Another job is already doing this.';

  @override
  String adminConflictNamed(String job) {
    return 'A $job job is already running.';
  }

  @override
  String get adminConflictOpen => 'Open it';

  @override
  String get adminSectionEmbeddings => 'Embeddings';

  @override
  String get adminSectionAudit => 'Catalog audit';

  @override
  String get adminSectionFeed => 'Feed and outfits';

  @override
  String get adminSectionStylist => 'Stylist and search';

  @override
  String get adminChipAudit => 'Audit';

  @override
  String get adminChipFeed => 'Feed';

  @override
  String get adminChipStylist => 'Stylist';

  @override
  String adminSectionRunning(int percent) {
    return 'Running · $percent%';
  }

  @override
  String get adminSectionIdle => 'Idle';

  @override
  String get adminSectionAttention => 'Needs attention';

  @override
  String get adminSectionUnavailable => 'Unavailable';

  @override
  String get adminSectionHistory => 'Recent jobs';

  @override
  String get adminShowAll => 'Show all';

  @override
  String adminHealthDatabase(String size) {
    return 'Database $size MB';
  }

  @override
  String get adminHealthRedisUp => 'Redis up';

  @override
  String get adminHealthRedisDown => 'Redis down';

  @override
  String adminAudited(String audited, String auditable) {
    return 'Audited $audited of $auditable';
  }

  @override
  String get adminAuditedLabel => 'Share of products audited';

  @override
  String adminReviewFindings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count findings',
      one: 'Review 1 finding',
    );
    return '$_temp0';
  }

  @override
  String get adminStartEmbedMissing => 'Embed missing';

  @override
  String get adminStartReembedAll => 'Re-embed all';

  @override
  String get adminStartAudit => 'Start an audit';

  @override
  String get adminStartBulkApply => 'Apply fixes in bulk';

  @override
  String get adminUnavailableProvider =>
      'The AI provider\'s key isn\'t set on the server';

  @override
  String get adminUnavailableOther =>
      'This job can\'t run on the server right now';

  @override
  String adminCatalogProducts(String count) {
    return '$count products';
  }

  @override
  String get adminCatalogTapeLabel =>
      'Share of products embedded, missing an embedding, and retired';

  @override
  String get adminTapeEmbedded => 'Embedded';

  @override
  String get adminTapeMissing => 'Missing';

  @override
  String get adminTapeRetired => 'Retired';

  @override
  String get adminAuditFlags => 'Audit flags';

  @override
  String get adminNoFlags => 'No open flags.';

  @override
  String adminVerdictCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get adminVerdictRetire => 'Retire';

  @override
  String get adminVerdictFix => 'Fix';

  @override
  String get adminVerdictReview => 'Review';

  @override
  String get adminVerdictOk => 'Fine';

  @override
  String get adminActionClearCache => 'Clear outfit cache';

  @override
  String get adminActionDropRetired => 'Clean the feed';

  @override
  String get adminJobsEmpty => 'No jobs yet.';

  @override
  String get adminJobEmbedMissing => 'Embed missing products';

  @override
  String get adminJobReembedAll => 'Re-embed everything';

  @override
  String get adminJobCatalogAudit => 'Catalog audit';

  @override
  String get adminJobBulkApply => 'Apply audit fixes';

  @override
  String get adminJobClearCache => 'Clear outfit cache';

  @override
  String get adminJobDropRetired => 'Clean the feed';

  @override
  String get adminJobUnknown => 'Other job';

  @override
  String get adminStatusQueued => 'Queued';

  @override
  String get adminStatusRunning => 'Running';

  @override
  String get adminStatusCancelling => 'Cancelling';

  @override
  String get adminStatusSucceeded => 'Done';

  @override
  String get adminStatusFailed => 'Failed';

  @override
  String get adminStatusCancelled => 'Cancelled';

  @override
  String get adminStatusInterrupted => 'Interrupted';

  @override
  String get adminStatusUnknown => 'Unknown';

  @override
  String adminJobProgress(String processed, String total) {
    return '$processed of $total';
  }

  @override
  String get adminJobProgressLabel => 'Job progress';

  @override
  String adminJobFailedCount(int count) {
    return '$count failed';
  }

  @override
  String adminJobRate(String rate) {
    return '$rate a minute';
  }

  @override
  String adminJobEta(String time) {
    return 'done around $time';
  }

  @override
  String adminJobStartedAt(String time) {
    return 'Started $time';
  }

  @override
  String adminJobFinishedAt(String time) {
    return 'Finished $time';
  }

  @override
  String adminJobStoppedAt(String time) {
    return 'Stopped $time';
  }

  @override
  String adminJobFailedAt(String time) {
    return 'Failed $time';
  }

  @override
  String get adminJobTitle => 'Job';

  @override
  String get adminJobDetails => 'Details';

  @override
  String get adminJobAttempt => 'Attempt';

  @override
  String get adminJobStarted => 'Started';

  @override
  String get adminJobFinished => 'Finished';

  @override
  String get adminJobStopped => 'Stopped';

  @override
  String get adminJobFailedLabel => 'Failed';

  @override
  String get adminJobErrors => 'Recent errors';

  @override
  String adminJobErrorItem(String id) {
    return 'Item $id';
  }

  @override
  String get adminJobCancel => 'Cancel job';

  @override
  String get adminJobCancelling => 'Cancelling…';

  @override
  String get adminJobCancelTitle => 'Cancel this job?';

  @override
  String get adminJobCancelBody =>
      'Work already done stays done. A cancelled job can\'t be resumed.';

  @override
  String get adminJobCancelConfirm => 'Cancel job';

  @override
  String get adminJobKeep => 'Keep running';

  @override
  String get adminJobResume => 'Resume';

  @override
  String get adminJobResuming => 'Resuming…';

  @override
  String adminJobStartTitle(String job) {
    return 'Start $job?';
  }

  @override
  String get adminJobStartConfirm => 'Yes, start';

  @override
  String get adminJobStartEmbedMissingBody =>
      'Embeds the products that have no embedding yet. This costs money.';

  @override
  String adminJobStartReembedBody(String model) {
    return 'Embeds the catalog with $model. This costs money.';
  }

  @override
  String get adminJobStartAuditBody =>
      'The judge checks the products. This costs money.';

  @override
  String get adminJobStartClearCacheBody =>
      'The cached outfits are removed for everyone.';

  @override
  String get adminJobStartDropRetiredBody =>
      'Removes unseen outfits that have a retired piece, a piece without wear facts, or a combination the rules don\'t allow. Likes, saves and seen outfits stay.';

  @override
  String adminJobResumeTitle(String job) {
    return 'Resume $job?';
  }

  @override
  String get adminJobResumeBody => 'It carries on from where it stopped.';

  @override
  String get adminJobResumeConfirm => 'Yes, resume';

  @override
  String get adminStartButton => 'Start';

  @override
  String get adminParamLimit => 'Limit';

  @override
  String get adminParamLimitHint => 'All';

  @override
  String get adminParamModel => 'Model';

  @override
  String get adminParamModelShadowNote =>
      'Fills the new embedding model\'s shadow index.';

  @override
  String get adminParamThresholds => 'Thresholds';

  @override
  String adminParamThresholdDefault(String value) {
    return 'Default $value';
  }

  @override
  String get adminParamThresholdInvalid => 'Enter a number from 0 to 1.';

  @override
  String get adminParamReaudit => 'Audit already-audited products again';

  @override
  String get adminParamReauditNote =>
      'Only products with open findings or an automatic OK are redone. Products you applied, retired or dismissed are never redone. Each one costs another call.';

  @override
  String get adminParamMinConfidence => 'Minimum confidence';

  @override
  String get adminCheckSingleItem => 'Outfit item';

  @override
  String get adminCheckName => 'Name';

  @override
  String get adminCheckGender => 'Gender';

  @override
  String get adminCheckArticleType => 'Type';

  @override
  String get adminCheckBaseColour => 'Colour';

  @override
  String get adminCheckUsage => 'Usage';

  @override
  String get adminModelChat => 'Chat';

  @override
  String get adminModelClassifier => 'Judge';

  @override
  String get adminModelEmbedding => 'Embedding';

  @override
  String get adminModelsGuard => 'Guard';

  @override
  String get adminModelsServerSet =>
      'Set on the server. It can\'t be changed here.';

  @override
  String adminModelSwitchTitle(String role) {
    return 'Switch the $role model?';
  }

  @override
  String adminModelSwitchBody(String model) {
    return 'Everyone will use $model from now on.';
  }

  @override
  String get adminModelSwitch => 'Switch';

  @override
  String get adminShadowHeading => 'New embedding model';

  @override
  String get adminShadowNone => 'No new embedding model is being filled.';

  @override
  String adminShadowFill(String filled, String total) {
    return '$filled of $total embedded';
  }

  @override
  String get adminShadowPrevious =>
      'The previous model is kept, so this can be rolled back.';

  @override
  String get adminShadowIndexReady => 'Search index ready';

  @override
  String get adminShadowIndexBuilding => 'Search index building';

  @override
  String adminShadowActivateNeedsFill(String total) {
    return 'Activate once all $total are embedded';
  }

  @override
  String get adminShadowActivateNeedsIndex =>
      'Activate once the search index is built';

  @override
  String get adminShadowActivateNeedsJob =>
      'Activate after the running embedding job';

  @override
  String adminShadowRollBackNeedsFill(String total) {
    return 'Roll back once all $total are embedded';
  }

  @override
  String get adminShadowRollBackNeedsIndex =>
      'Roll back once the search index is built';

  @override
  String get adminShadowRollBackNeedsJob =>
      'Roll back after the running embedding job';

  @override
  String get adminShadowActivate => 'Activate';

  @override
  String adminShadowActivateTitle(String model) {
    return 'Switch search to $model?';
  }

  @override
  String get adminShadowActivateBody =>
      'Search and outfits start using the new embeddings. You can roll back afterwards.';

  @override
  String get adminShadowRollBack => 'Roll back';

  @override
  String get adminShadowRollBackTitle => 'Roll back to the previous model?';

  @override
  String get adminShadowRollBackBody =>
      'Search goes back to the previous embeddings.';

  @override
  String get adminShadowDiscard => 'Discard';

  @override
  String get adminShadowDiscardTitle => 'Discard the new embeddings?';

  @override
  String get adminShadowDiscardBody =>
      'What has been embedded so far is deleted.';

  @override
  String get adminShadowFillNew => 'Fill a new model';

  @override
  String get adminAuditTitle => 'Catalog audit';

  @override
  String get adminAuditQueue => 'Queue';

  @override
  String get adminAuditReviewedTab => 'Reviewed';

  @override
  String adminAuditCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audits to review',
      one: '1 audit to review',
      zero: 'Nothing to review',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditAllVerdicts => 'All';

  @override
  String get adminAuditAllRoles => 'Any piece';

  @override
  String get adminAuditEmpty => 'Nothing left to review.';

  @override
  String get adminAuditEmptyReviewed => 'Nothing has been reviewed yet.';

  @override
  String get adminBulkAction => 'Apply many fixes';

  @override
  String get adminAuditSwipeApply => 'Apply';

  @override
  String get adminAuditSwipeDismiss => 'Looks fine';

  @override
  String get adminAuditUnnamed => 'Unnamed product';

  @override
  String adminAuditShowFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters ($count on)',
      zero: 'Filters',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditHideFilters => 'Hide filters';

  @override
  String adminAuditFineChecks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks are fine',
      one: '1 check is fine',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditChecks => 'Checks';

  @override
  String get adminAuditDescriptionMore => 'Show description';

  @override
  String get adminAuditDescriptionLess => 'Hide description';

  @override
  String get adminAuditRetireWhy =>
      'This isn\'t something worn as part of an outfit, or it\'s more than one item.';

  @override
  String get adminAuditReviewName => 'The name may not match the picture.';

  @override
  String get adminAuditReviewNoFix =>
      'No confident fix. Check the flagged values below.';

  @override
  String adminAuditApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count changes',
      one: 'Apply 1 change',
    );
    return '$_temp0';
  }

  @override
  String get adminAuditRetire => 'Retire';

  @override
  String get adminAuditLooksFine => 'Looks fine';

  @override
  String get adminAuditUseChange => 'Use this change';

  @override
  String get adminAuditUsingChange => 'Using this change';

  @override
  String adminAuditChange(String current, String target) {
    return '$current → $target';
  }

  @override
  String get adminAuditNotSet => 'not set';

  @override
  String get adminAuditEdited => 'Edited by you';

  @override
  String adminAuditConfidenceLabel(int percent) {
    return '$percent% is the judge\'s confidence';
  }

  @override
  String adminAuditConfidence(int percent) {
    return '$percent% sure';
  }

  @override
  String get adminAuditEdit => 'Change';

  @override
  String adminAuditKeeps(int percent) {
    return 'The judge keeps it, $percent% sure';
  }

  @override
  String get adminAuditNoSuggestion => 'The judge didn\'t suggest a value';

  @override
  String adminAuditQuickPick(String value, int percent) {
    return '$value $percent%';
  }

  @override
  String get adminAuditByHand => 'By hand';

  @override
  String get adminAuditedScope => 'Only products that can appear in outfits.';

  @override
  String get adminJobBulkRetire => 'Retire in bulk';

  @override
  String get adminBulkRetireBody =>
      'Retires every open finding whose outfit-item score is at or below this value. Each product can be restored from Reviewed.';

  @override
  String get adminParamMaxScore => 'Maximum score';

  @override
  String adminAtMostPercent(int percent) {
    return '≤ $percent%';
  }

  @override
  String adminBulkRetireCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String adminBulkRetireButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retire $count products',
      one: 'Retire 1 product',
    );
    return '$_temp0';
  }

  @override
  String get adminBulkRetireNone => 'Nothing at or below this score.';

  @override
  String adminBulkRetireConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count products will be retired. Each can be restored from Reviewed.',
      one: '1 product will be retired. It can be restored from Reviewed.',
    );
    return '$_temp0';
  }

  @override
  String adminBulkRetireSummary(int retired, int skipped) {
    return '$retired retired · $skipped skipped';
  }

  @override
  String get adminAuditCategoryFollows =>
      'The outfit role follows this change.';

  @override
  String get adminAuditApplied => 'Changes applied';

  @override
  String get adminAuditRetired => 'Product retired';

  @override
  String get adminAuditDismissed => 'Marked as fine';

  @override
  String get adminAuditReverted => 'Changes reverted';

  @override
  String get adminAuditReopened => 'Back in the queue';

  @override
  String get adminAuditRevert => 'Revert changes';

  @override
  String get adminAuditReopen => 'Reopen';

  @override
  String get adminAuditStatusApplied => 'Applied';

  @override
  String get adminAuditStatusRetired => 'Retired';

  @override
  String get adminAuditStatusDismissed => 'Dismissed';

  @override
  String get adminAuditStatusOpen => 'Open';

  @override
  String adminVocabularyTitle(String attribute) {
    return 'Pick $attribute';
  }

  @override
  String get adminVocabularySearch => 'Search values';

  @override
  String get adminBulkTitle => 'Apply many fixes';

  @override
  String get adminBulkBody =>
      'Applies every fix at or above this confidence, as one job.';

  @override
  String adminBulkCounts(int audits, int changes) {
    return '$audits audits, $changes changes';
  }

  @override
  String adminBulkApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count audits',
      one: 'Apply 1 audit',
    );
    return '$_temp0';
  }

  @override
  String get adminBulkLowConfidenceNote =>
      'Low-confidence suggestions are often wrong. Check a few in the queue before applying them in bulk.';

  @override
  String get adminBulkNone => 'Nothing reaches this confidence.';

  @override
  String get feedEndTitle => 'You\'ve seen everything for now';

  @override
  String get feedEndBody =>
      'We\'re styling more looks. Check back in a moment.';

  @override
  String get feedLookAgain => 'Look again';

  @override
  String get feedLookingAgain => 'Looking';

  @override
  String get tryonTryItOnFree => 'Try it on · 1 free';

  @override
  String get tryonFreeNote =>
      'Your first try-on is on us. It only counts if it finishes.';

  @override
  String get tryonRedoConfirmFree => 'This uses your free try-on.';

  @override
  String get tryonRedoLocked => 'Redo · Premium';

  @override
  String get tryonLockedTitle => 'Try-on is a Premium feature';

  @override
  String get tryonLockedBody =>
      'You\'ve used your free try-on. Premium lets you see any outfit on you, as often as you like.';

  @override
  String get tryonLockedAsk => 'Ask the Sewlect team to upgrade your account.';

  @override
  String get profilePremiumTag => 'Premium';

  @override
  String get adminSectionOutfitFacts => 'Outfit facts';

  @override
  String get adminSectionUsers => 'Users';

  @override
  String get adminJobPinRepair => 'Restore ethnic values';

  @override
  String get adminJobWearProfile => 'Outfit facts profile';

  @override
  String get adminActionWearProfile => 'Profile the catalog';

  @override
  String get adminPinRepairBody =>
      'Kurtas, sarees, salwars and other traditional pieces are always Ethnic. This puts back the value on every one that lost it, and drops open suggestions to change it.';

  @override
  String get adminJobStartPinRepairBody =>
      'Ethnic values are put back on the products that lost them.';

  @override
  String get adminJobStartPinRepairDryBody =>
      'Nothing changes. The job only counts what it would restore.';

  @override
  String get adminJobStartWearBody =>
      'The outfit facts are worked out for the products. The judge answers what the rules can\'t. This costs money.';

  @override
  String get adminParamDryRun => 'Dry run';

  @override
  String get adminParamDryRunNote =>
      'Counts what would change, without changing anything.';

  @override
  String adminPinRepairSummary(int restored, int undone, int cleared) {
    return '$restored restored · $undone applied fixes undone · $cleared open findings cleared';
  }

  @override
  String adminSummaryDryRun(String summary) {
    return 'Dry run: $summary';
  }

  @override
  String adminWearProfiled(String profiled, String profilable) {
    return 'Profiled $profiled of $profilable';
  }

  @override
  String get adminWearProfiledLabel => 'Share of products with outfit facts';

  @override
  String get adminWearScope =>
      'Warmth, formality, tradition, pattern, layer and length for every piece that can appear in outfits.';

  @override
  String adminWearSummary(int profiled, int calls) {
    return '$profiled profiled · $calls judge calls';
  }

  @override
  String adminWearSources(String attribute, int rule, int keyword, int judge) {
    return '$attribute: $rule by rule · $keyword by keyword · $judge by judge';
  }

  @override
  String get adminWearWarmth => 'Warmth';

  @override
  String get adminWearFormality => 'Formality';

  @override
  String get adminWearTradition => 'Tradition';

  @override
  String get adminWearPattern => 'Pattern';

  @override
  String get adminWearLayer => 'Layer';

  @override
  String get adminWearLength => 'Length';

  @override
  String get adminUsersSearchHint => 'Start of an email address';

  @override
  String get adminUsersSearchClear => 'Clear search';

  @override
  String get adminUsersSearch => 'Search by email';

  @override
  String adminUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String adminUsersEmpty(String query) {
    return 'No one with an email starting with “$query”.';
  }

  @override
  String get adminUsersNone => 'No accounts yet.';

  @override
  String adminUsersJoined(String date) {
    return 'Joined $date';
  }

  @override
  String adminUsersTryons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count try-ons',
      one: '1 try-on',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersFreeUsed => 'free try-on used';

  @override
  String get adminUsersFreeAvailable => 'free try-on available';

  @override
  String get adminUsersAdminTag => 'Admin';

  @override
  String get adminUsersStandard => 'Standard';

  @override
  String get adminUsersPremium => 'Premium';

  @override
  String get adminUsersChanging => 'Changing the role';

  @override
  String get adminUsersShowMore => 'Show more';

  @override
  String adminUsersMakePremiumTitle(String email) {
    return 'Make $email Premium?';
  }

  @override
  String get adminUsersMakePremiumBody => 'They can start try-ons right away.';

  @override
  String get adminUsersMakePremium => 'Make Premium';

  @override
  String adminUsersRemovePremiumTitle(String email) {
    return 'Remove Premium from $email?';
  }

  @override
  String get adminUsersRemovePremiumBody => 'They keep their past try-ons.';

  @override
  String get adminUsersRemovePremium => 'Remove Premium';

  @override
  String get adminUsersRoleConflict =>
      'This account\'s role can\'t be changed here.';

  @override
  String get seasonChipLabel => 'By current season';

  @override
  String get seasonChipSemantics => 'Match the current season';

  @override
  String get seasonToastOn => 'Showing outfits for this season';

  @override
  String get seasonToastOff => 'Showing outfits for any season';

  @override
  String get seasonToastSaved => 'Saved. New outfits will follow it';

  @override
  String get profileSeasonTitle => 'Match the current season';

  @override
  String get profileSeasonNote =>
      'Starting pieces follow the season: warmer in winter, lighter in summer.';

  @override
  String get feedSearchRelaxedWarmth =>
      'Mixing warm and light pieces, as you asked';

  @override
  String get feedSearchRelaxedFormality =>
      'Mixing dressy and casual pieces, as you asked';

  @override
  String get feedSearchRelaxedBoth =>
      'Mixing warmth and formality, as you asked';

  @override
  String get failureOutfitRuleViolation =>
      'This piece doesn\'t go with the rest of the outfit';

  @override
  String get wearFactsAction => 'Fix facts';

  @override
  String get wearFactsTitle => 'Fix facts';

  @override
  String wearFactsSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count changes',
      one: 'Save 1 change',
      zero: 'Save changes',
    );
    return '$_temp0';
  }

  @override
  String get wearFactsSaving => 'Saving…';

  @override
  String get wearFactsSaved => 'Facts saved';

  @override
  String wearFactsProfiledOn(String date) {
    return 'Profiled on $date';
  }

  @override
  String get wearFactsNotProfiled => 'Not profiled yet';

  @override
  String wearFactGroupLabel(String label, String source) {
    return '$label, $source';
  }

  @override
  String get wearSourceRule => 'Rule';

  @override
  String get wearSourceKeyword => 'Keyword';

  @override
  String wearSourceJudge(int percent) {
    return 'Judge · $percent%';
  }

  @override
  String get wearSourceJudgeBare => 'Judge';

  @override
  String get wearSourceManual => 'Manual';

  @override
  String get wearSpokenRule => 'from a rule';

  @override
  String get wearSpokenKeyword => 'from a keyword';

  @override
  String wearSpokenJudge(int percent) {
    return 'from the judge, $percent%';
  }

  @override
  String get wearSpokenJudgeBare => 'from the judge';

  @override
  String get wearSpokenManual => 'set by hand';

  @override
  String get wearSpokenPending => 'changed by hand, not saved yet';

  @override
  String get wearValueLight => 'Light';

  @override
  String get wearValueMedium => 'Medium';

  @override
  String get wearValueHeavy => 'Heavy';

  @override
  String get wearValueAny => 'Any';

  @override
  String get wearValueActive => 'Active';

  @override
  String get wearValueCasual => 'Casual';

  @override
  String get wearValueSmart => 'Smart';

  @override
  String get wearValueFormal => 'Formal';

  @override
  String get wearValueWestern => 'Western';

  @override
  String get wearValueEthnic => 'Ethnic';

  @override
  String get wearValueUniversal => 'Universal';

  @override
  String get wearValuePlain => 'Plain';

  @override
  String get wearValueSubtle => 'Subtle';

  @override
  String get wearValueBold => 'Bold';

  @override
  String get wearValueUnderlayer => 'Tee or vest top';

  @override
  String get wearValueCollared => 'Shirt or blouse';

  @override
  String get wearValueBulky => 'Sweater or kurta';

  @override
  String get wearValueOpen => 'Open jacket';

  @override
  String get wearValueVest => 'Vest';

  @override
  String get wearValueHooded => 'Hooded';

  @override
  String get wearValueCoat => 'Coat';

  @override
  String get wearValueShort => 'Short';

  @override
  String get wearValueKnee => 'Knee';

  @override
  String get wearValueLong => 'Long';

  @override
  String get adminParamMode => 'Mode';

  @override
  String get wearModeNew => 'New';

  @override
  String get wearModeRules => 'Rules only';

  @override
  String get wearModeAll => 'Everything';

  @override
  String get wearModeNewNote => 'Profiles pieces that aren\'t done yet.';

  @override
  String get wearModeRulesNote =>
      'Re-applies the rules to profiled pieces. Free: no judge calls. Values from the judge or set by hand stay.';

  @override
  String get wearModeAllNote =>
      'Profiles every piece again with the judge. Values set by hand stay. Each piece costs another call.';

  @override
  String get adminJobStartWearRulesBody =>
      'The rules are applied again to the profiled pieces. Nothing is sent to the judge.';

  @override
  String get adminJobRescore => 'Re-score outfits';

  @override
  String get adminActionRescore => 'Re-score outfits';

  @override
  String get adminJobStartRescoreBody =>
      'Re-scores existing outfits with the new score. The feed order doesn\'t change.';

  @override
  String get adminSummaryRescored => 'Re-scored';

  @override
  String get adminSummarySkippedNoFacts => 'Skipped (piece without facts)';

  @override
  String get adminSummaryRemoved => 'Removed';

  @override
  String get adminSummaryRetiredPiece => 'Retired piece';

  @override
  String get adminSummaryNoWearFacts => 'No wear facts';

  @override
  String get adminSummaryBreaksRule => 'Breaks a rule';

  @override
  String get adminSummaryChanged => 'Changed';

  @override
  String get adminWearAuditNote => 'Only pieces the audit has passed';

  @override
  String get feedSourceForYou => 'For you';

  @override
  String get feedSourceNewStyles => 'New styles';

  @override
  String get feedSourceLikedByOthers => 'Liked by others';

  @override
  String feedCardWithSource(String source, String summary) {
    return '$source. $summary';
  }

  @override
  String get profileBudgetFeedRestarted =>
      'Your feed will follow your new budget';

  @override
  String get profileBudgetFeedLater =>
      'Saved. New outfits will follow your new budget';

  @override
  String get profileStylesFeedRestarted =>
      'Your feed will follow your new styles';

  @override
  String get feedBuildingHint =>
      'Almost there. Picking pieces that go together.';

  @override
  String adminPopularOutfits(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted popular outfits (2+ likes in 30 days)',
      one: '1 popular outfit (2+ likes in 30 days)',
    );
    return '$_temp0';
  }

  @override
  String adminPopularityRefreshed(String when) {
    return '· refreshed $when';
  }

  @override
  String get adminPopularityPending => 'Popularity not counted yet';

  @override
  String get listSeparator => ' · ';
}
