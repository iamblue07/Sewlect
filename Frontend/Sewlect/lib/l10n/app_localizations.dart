import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The app name, shown by the OS in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Sewlect'**
  String get appTitle;

  /// Bottom navigation label of the Feed tab.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// Bottom navigation label of the Stylist tab.
  ///
  /// In en, this message translates to:
  /// **'Stylist'**
  String get navStylist;

  /// Bottom navigation label of the Saved tab.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// Bottom navigation label of the Profile tab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Title of the Feed page, next to the brand.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedTitle;

  /// Title of the panel shown while the first feed page is prepared; also its progress label.
  ///
  /// In en, this message translates to:
  /// **'Building your feed'**
  String get feedBuildingTitle;

  /// Line under the building-your-feed title.
  ///
  /// In en, this message translates to:
  /// **'Matching pieces to your styles'**
  String get feedBuildingLine;

  /// Empty state when the feed has no outfits.
  ///
  /// In en, this message translates to:
  /// **'No outfits yet'**
  String get feedEmpty;

  /// Accessibility label of the like toggle when the outfit is not liked.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// Accessibility label of the like toggle when the outfit is liked.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get feedUnlike;

  /// Accessibility label of the save toggle when the outfit is not saved.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feedSave;

  /// Accessibility label of the save toggle when the outfit is saved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get feedUnsave;

  /// Caption on the hang tag beside the match ring: what the percentage is, and the piece count.
  ///
  /// In en, this message translates to:
  /// **'match · {count, plural, =1{1 piece} other{{count} pieces}}'**
  String feedMatchCaption(int count);

  /// Caption on the hang tag when the outfit has no match value: the piece count only.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String feedPiecesCaption(int count);

  /// Accessibility summary of an outfit card without a match value.
  ///
  /// In en, this message translates to:
  /// **'Outfit, {count, plural, =1{1 piece} other{{count} pieces}}, {price}'**
  String feedCardSummary(int count, String price);

  /// Accessibility summary of an outfit card with a match value.
  ///
  /// In en, this message translates to:
  /// **'Outfit, {count, plural, =1{1 piece} other{{count} pieces}}, {price}, {percent}% match'**
  String feedCardSummaryMatch(int count, String price, int percent);

  /// Fallback text on a product photo that failed to load, when the product has no name.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get feedImageUnavailable;

  /// Hint in the feed's search bar when searching for oneself.
  ///
  /// In en, this message translates to:
  /// **'Describe an outfit'**
  String get feedSearchHint;

  /// Hint in the feed's search bar when 'For someone else' is chosen.
  ///
  /// In en, this message translates to:
  /// **'Who\'s it for, and the budget?'**
  String get feedSearchHintSomeoneElse;

  /// Accessibility label of the feed's search field.
  ///
  /// In en, this message translates to:
  /// **'Search outfits'**
  String get feedSearchField;

  /// Accessibility label of the search bar's reset button, and the button under a search message.
  ///
  /// In en, this message translates to:
  /// **'Back to your feed'**
  String get feedSearchBackToFeed;

  /// Chip under the search bar: search with the user's profile.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get feedSearchForMe;

  /// Chip under the search bar, and label over results: the search ignores the user's profile.
  ///
  /// In en, this message translates to:
  /// **'For someone else'**
  String get feedSearchForSomeoneElse;

  /// Label over search results: the search used the user's profile.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedSearchForYou;

  /// Number of outfits a search found.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 outfit} other{{count} outfits}}'**
  String feedSearchOutfitCount(int count);

  /// Quiet line over search results when the backend fell back to broader looks.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t match that exactly. Here are some looks to start from.'**
  String get feedSearchFallback;

  /// Accessibility label of the progress shown while a search runs.
  ///
  /// In en, this message translates to:
  /// **'Searching outfits'**
  String get feedSearching;

  /// First stage caption while a search runs.
  ///
  /// In en, this message translates to:
  /// **'Reading your description'**
  String get feedSearchStageReading;

  /// Second stage caption while a search runs.
  ///
  /// In en, this message translates to:
  /// **'Finding pieces'**
  String get feedSearchStageFinding;

  /// Last stage caption while a search runs.
  ///
  /// In en, this message translates to:
  /// **'Putting outfits together'**
  String get feedSearchStageComposing;

  /// Shown when the hourly search budget is used up.
  ///
  /// In en, this message translates to:
  /// **'You\'ve searched a lot this hour. Try again later.'**
  String get feedSearchRateLimited;

  /// Shown when a search fails and can be tried again.
  ///
  /// In en, this message translates to:
  /// **'The search didn\'t work this time.'**
  String get feedSearchFailed;

  /// Shown when a search returns no outfits.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched that. Try describing it differently.'**
  String get feedSearchNoMatches;

  /// Title of the outfit page.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get outfitTitle;

  /// Accessibility label of the outfit page's back control.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get outfitBack;

  /// Rail title for the outerwear piece.
  ///
  /// In en, this message translates to:
  /// **'Outerwear'**
  String get outfitRoleOuterwear;

  /// Rail title for the top.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get outfitRoleTop;

  /// Rail title for the full-body piece.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get outfitRoleFullBody;

  /// Rail title for the bottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get outfitRoleBottom;

  /// Rail title for the footwear.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get outfitRoleFootwear;

  /// Rail title for the accessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get outfitRoleAccessory;

  /// Label on the piece currently in the outfit.
  ///
  /// In en, this message translates to:
  /// **'On look'**
  String get outfitOnLook;

  /// Rail action that loads more alternatives.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get outfitSeeMore;

  /// Rail action label while more alternatives load.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get outfitSeeingMore;

  /// Title of the empty outerwear rail and label of its empty slot.
  ///
  /// In en, this message translates to:
  /// **'Add outerwear'**
  String get outfitAddOuterwear;

  /// Title of the empty accessory rail and label of its empty slot.
  ///
  /// In en, this message translates to:
  /// **'Add accessory'**
  String get outfitAddAccessory;

  /// Text under the AI orb at the start of every rail.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get outfitAiBubble;

  /// Accessibility label of the AI bubble at the start of a rail.
  ///
  /// In en, this message translates to:
  /// **'Refine with AI'**
  String get outfitRefineWithAi;

  /// Rail header while its AI panel is open; the role name is in lower case.
  ///
  /// In en, this message translates to:
  /// **'Change the {role}'**
  String outfitMenuTitle(String role);

  /// Label of the free-text refinement field in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Describe it…'**
  String get outfitRefineDescribe;

  /// Accessibility label of the send button of the free-text refinement field.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get outfitRefineSend;

  /// Text of the chip that marks a refined rail; the label is the quick refinement or the user's description.
  ///
  /// In en, this message translates to:
  /// **'“{label}”'**
  String outfitRefinementLabel(String label);

  /// Accessibility label of the chip that removes a rail's refinement.
  ///
  /// In en, this message translates to:
  /// **'Clear refinement: {label}'**
  String outfitRefinementClear(String label);

  /// Message tile shown in a rail when a refinement found no pieces.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched, try other words'**
  String get outfitRefineNothing;

  /// Announcement while a rail's refinement is loading.
  ///
  /// In en, this message translates to:
  /// **'Finding new pieces'**
  String get outfitRefining;

  /// Toast shown when a refinement request fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refine this piece. Try again.'**
  String get outfitRefineFailed;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'More formal'**
  String get outfitQuickMoreFormal;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'More casual'**
  String get outfitQuickMoreCasual;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Darker'**
  String get outfitQuickDarker;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get outfitQuickLighter;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Warmer'**
  String get outfitQuickWarmer;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Long sleeves'**
  String get outfitQuickLongSleeves;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get outfitQuickLonger;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Shorter'**
  String get outfitQuickShorter;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Wider leg'**
  String get outfitQuickWiderLeg;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Slimmer'**
  String get outfitQuickSlimmer;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Dressier'**
  String get outfitQuickDressier;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get outfitQuickSneakers;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get outfitQuickBoots;

  /// Quick refinement chip in a rail's AI panel.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get outfitQuickSmaller;

  /// Quick refinement chip in a rail's AI panel; it sorts the rail's pieces by price without a request.
  ///
  /// In en, this message translates to:
  /// **'Cheaper'**
  String get outfitQuickCheaper;

  /// Accessibility description of the like count under the like button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 like} other{{count} likes}}'**
  String outfitLikes(int count);

  /// Accessibility label of an alternative tile on a rail.
  ///
  /// In en, this message translates to:
  /// **'{name}, {price}'**
  String outfitPieceLabel(String name, String price);

  /// Accessibility label of the current piece tile on a rail.
  ///
  /// In en, this message translates to:
  /// **'{name}, on the look, {price}'**
  String outfitCurrentPieceLabel(String name, String price);

  /// Name used in labels when a product has no name.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get outfitUnnamedPiece;

  /// Inline message in place of the rails' alternatives when they fail to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the alternatives.'**
  String get outfitRailsFailed;

  /// Piece sheet action that replaces the current piece with the shown one.
  ///
  /// In en, this message translates to:
  /// **'Swap in'**
  String get outfitSwapIn;

  /// Piece sheet action label while the swap runs.
  ///
  /// In en, this message translates to:
  /// **'Swapping in'**
  String get outfitSwappingIn;

  /// Piece sheet action that adds the shown piece to the outfit.
  ///
  /// In en, this message translates to:
  /// **'Add to outfit'**
  String get outfitAddToOutfit;

  /// Piece sheet action label while the add runs.
  ///
  /// In en, this message translates to:
  /// **'Adding'**
  String get outfitAdding;

  /// Piece sheet action that removes the current piece from the outfit.
  ///
  /// In en, this message translates to:
  /// **'Remove from outfit'**
  String get outfitRemoveFromOutfit;

  /// Piece sheet action label while the removal runs.
  ///
  /// In en, this message translates to:
  /// **'Removing'**
  String get outfitRemoving;

  /// Toast shown after a swap, add or remove.
  ///
  /// In en, this message translates to:
  /// **'Outfit updated'**
  String get outfitUpdated;

  /// Toast action that restores the previous outfit.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get outfitUndo;

  /// Piece sheet label for the article type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get pieceAttributeType;

  /// Piece sheet label for the colours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get pieceAttributeColours;

  /// Piece sheet label for the fit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get pieceAttributeFit;

  /// Piece sheet label for the silhouette.
  ///
  /// In en, this message translates to:
  /// **'Silhouette'**
  String get pieceAttributeSilhouette;

  /// Piece sheet label for the pattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get pieceAttributePattern;

  /// Piece sheet label for the material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get pieceAttributeMaterial;

  /// Piece sheet label for the formality.
  ///
  /// In en, this message translates to:
  /// **'Formality'**
  String get pieceAttributeFormality;

  /// Piece sheet label for the occasion.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get pieceAttributeOccasion;

  /// Piece sheet label for the season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get pieceAttributeSeason;

  /// Piece sheet label for the style tags.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get pieceAttributeStyles;

  /// Title of the Stylist page.
  ///
  /// In en, this message translates to:
  /// **'Stylist'**
  String get stylistTitle;

  /// Title of the Saved page.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// Number of outfits under the Saved page title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 outfit} other{{count} outfits}}'**
  String savedCount(int count);

  /// Segment of the Saved page listing saved outfits.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedSegmentSaved;

  /// Segment of the Saved page listing liked outfits.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get savedSegmentLiked;

  /// Title of the empty Saved segment.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// Line of the empty Saved segment.
  ///
  /// In en, this message translates to:
  /// **'Save an outfit and it will wait for you here.'**
  String get savedEmptyMessage;

  /// Title of the empty Liked segment.
  ///
  /// In en, this message translates to:
  /// **'No likes yet'**
  String get likedEmptyTitle;

  /// Line of the empty Liked segment.
  ///
  /// In en, this message translates to:
  /// **'Like an outfit and you\'ll find it here.'**
  String get likedEmptyMessage;

  /// Button of an empty Saved or Liked segment that switches to the feed.
  ///
  /// In en, this message translates to:
  /// **'Browse the feed'**
  String get savedBrowseFeed;

  /// Text of the retry tile at the end of the Saved grid.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get savedLoadMoreFailed;

  /// Accessibility label of an outfit tile on the Saved page.
  ///
  /// In en, this message translates to:
  /// **'Outfit, {price}'**
  String savedTileLabel(String price);

  /// Accessibility label of the share button of an outfit.
  ///
  /// In en, this message translates to:
  /// **'Share outfit'**
  String get outfitShare;

  /// Text handed to the share sheet for an outfit.
  ///
  /// In en, this message translates to:
  /// **'Have a look at this outfit on Sewlect: {link}'**
  String outfitShareText(String link);

  /// Subject used by share targets that have one, such as e-mail.
  ///
  /// In en, this message translates to:
  /// **'An outfit on Sewlect'**
  String get outfitShareSubject;

  /// Onboarding header: the current step and the step count.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// Accessibility label of the onboarding back control.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// Primary button that saves an onboarding step and moves on.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Announced while an onboarding step saves.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get onboardingSaving;

  /// Announced while an onboarding step loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get onboardingLoading;

  /// Title of onboarding step 1.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get onboardingProfileTitle;

  /// Lead text of onboarding step 1.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself, then choose who models your try-ons.'**
  String get onboardingProfileLead;

  /// Notice when continuing without a catalog.
  ///
  /// In en, this message translates to:
  /// **'Choose a catalog. You can\'t change it later.'**
  String get onboardingCatalogRequired;

  /// Heading of the catalog (sex) block.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get onboardingCatalogHeading;

  /// Explains what the catalog choice does.
  ///
  /// In en, this message translates to:
  /// **'This chooses which pieces you see.'**
  String get onboardingCatalogExplanation;

  /// Catalog option for women's pieces.
  ///
  /// In en, this message translates to:
  /// **'Women\'s'**
  String get onboardingSexFemale;

  /// Catalog option for men's pieces.
  ///
  /// In en, this message translates to:
  /// **'Men\'s'**
  String get onboardingSexMale;

  /// Catalog option for all pieces.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get onboardingSexOther;

  /// Notice that the catalog choice is permanent.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change your catalog later.'**
  String get onboardingCatalogWriteOnce;

  /// Accessibility label of the lock shown next to a saved catalog.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get onboardingLocked;

  /// Heading of the try-on photo rail.
  ///
  /// In en, this message translates to:
  /// **'Your try-on model'**
  String get onboardingPhotoHeading;

  /// Explains the try-on photo rail.
  ///
  /// In en, this message translates to:
  /// **'Pick who wears the outfits in your try-ons.'**
  String get onboardingPhotoExplanation;

  /// Shown instead of the model rail before a catalog is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose your catalog to see the models.'**
  String get onboardingPhotoNeedsCatalog;

  /// Notice when continuing without a try-on photo.
  ///
  /// In en, this message translates to:
  /// **'Pick a model or upload a photo of yourself.'**
  String get onboardingPhotoRequired;

  /// Accessibility label of the user's own photo in the rail.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get onboardingOwnPhotoLabel;

  /// Heading of the own-photo upload block.
  ///
  /// In en, this message translates to:
  /// **'Would you like to be the model?'**
  String get onboardingUploadHeading;

  /// Lead of the own-photo upload block, followed by the photo tips.
  ///
  /// In en, this message translates to:
  /// **'Upload a full-body photo of yourself. For the best try-ons:'**
  String get onboardingUploadLead;

  /// Announced while a picked photo is processed.
  ///
  /// In en, this message translates to:
  /// **'Preparing your photo'**
  String get onboardingPreparingPhoto;

  /// Accessibility label of a default model photo.
  ///
  /// In en, this message translates to:
  /// **'Model {number} of {count}'**
  String onboardingModelLabel(int number, int count);

  /// Toast when a picked photo can't be opened or processed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t use that photo. Try another one.'**
  String get onboardingPhotoUnreadable;

  /// Photo guidance tip.
  ///
  /// In en, this message translates to:
  /// **'Your full body, head to toe'**
  String get onboardingGuidanceFullBody;

  /// Photo guidance tip.
  ///
  /// In en, this message translates to:
  /// **'Facing the camera'**
  String get onboardingGuidanceFacing;

  /// Photo guidance tip.
  ///
  /// In en, this message translates to:
  /// **'A plain background'**
  String get onboardingGuidanceBackground;

  /// Photo guidance tip.
  ///
  /// In en, this message translates to:
  /// **'Fitted clothes'**
  String get onboardingGuidanceClothes;

  /// Photo guidance tip.
  ///
  /// In en, this message translates to:
  /// **'Good light'**
  String get onboardingGuidanceLight;

  /// Upload block button that opens the photo picker.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get onboardingChooseFromGallery;

  /// Upload block button that opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get onboardingTakePhoto;

  /// Heading of the personal details block in step 1.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get onboardingAboutTitle;

  /// Label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get onboardingNameLabel;

  /// Label of the birth date field.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get onboardingBirthDateLabel;

  /// Format hint of the birth date field.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get onboardingBirthDateHint;

  /// Label of the height field.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get onboardingHeightLabel;

  /// Label of the weight field.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get onboardingWeightLabel;

  /// Label of the foot length field.
  ///
  /// In en, this message translates to:
  /// **'Foot length (cm)'**
  String get onboardingFootLengthLabel;

  /// Hint of an optional field.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get onboardingOptional;

  /// Name field issue: nothing entered.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get onboardingNameEmpty;

  /// Name field issue: too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String onboardingNameTooLong(int max);

  /// Birth date field issue: nothing entered.
  ///
  /// In en, this message translates to:
  /// **'Enter your birth date.'**
  String get onboardingBirthDateEmpty;

  /// Birth date field issue: incomplete or malformed.
  ///
  /// In en, this message translates to:
  /// **'Use the format DD/MM/YYYY.'**
  String get onboardingBirthDateInvalid;

  /// Birth date field issue: not a calendar date.
  ///
  /// In en, this message translates to:
  /// **'That date doesn\'t exist.'**
  String get onboardingBirthDateImpossible;

  /// Birth date field issue: today or later.
  ///
  /// In en, this message translates to:
  /// **'Your birth date must be in the past.'**
  String get onboardingBirthDateNotInPast;

  /// Measurement field issue: not a number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get onboardingMeasurementInvalid;

  /// Measurement field issue: more than one decimal.
  ///
  /// In en, this message translates to:
  /// **'Use at most one decimal.'**
  String get onboardingMeasurementTooPrecise;

  /// Measurement field issue: outside the allowed range.
  ///
  /// In en, this message translates to:
  /// **'Enter a value above 0 and up to {max}.'**
  String onboardingMeasurementOutOfRange(int max);

  /// Title of onboarding step 3.
  ///
  /// In en, this message translates to:
  /// **'Style and budget'**
  String get onboardingStyleTitle;

  /// Lead text of onboarding step 3.
  ///
  /// In en, this message translates to:
  /// **'Your feed uses both. Change them anytime in your profile.'**
  String get onboardingStyleLead;

  /// Heading of the budget block, also the slider's label.
  ///
  /// In en, this message translates to:
  /// **'Budget per outfit'**
  String get onboardingBudgetHeading;

  /// Budget value meaning no budget limit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get onboardingNoLimit;

  /// A whole euro amount on the budget slider.
  ///
  /// In en, this message translates to:
  /// **'€{amount}'**
  String onboardingEuroAmount(int amount);

  /// Hint under the budget slider: the highest price per piece.
  ///
  /// In en, this message translates to:
  /// **'Pieces up to €{amount} each'**
  String onboardingPieceCap(int amount);

  /// Heading of the styles block.
  ///
  /// In en, this message translates to:
  /// **'Styles you wear'**
  String get onboardingStylesHeading;

  /// How many styles are picked.
  ///
  /// In en, this message translates to:
  /// **'{count} picked'**
  String onboardingStylesPicked(int count);

  /// Notice when continuing without a style.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one style.'**
  String get onboardingStylesRequired;

  /// Toast action that reveals the error reference.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get toastDetails;

  /// Toast action that hides the error reference.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get toastHideDetails;

  /// Toast action that copies the error reference.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get toastCopy;

  /// Toast action label after the error reference was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get toastCopied;

  /// The error reference shown in a toast's details.
  ///
  /// In en, this message translates to:
  /// **'Reference {correlationId}'**
  String toastReference(String correlationId);

  /// Generic message for a rejected request.
  ///
  /// In en, this message translates to:
  /// **'Some details need another look. Check them and try again.'**
  String get failureValidation;

  /// Generic message when the session is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to continue.'**
  String get failureUnauthenticated;

  /// Generic message for a forbidden request.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get failureForbidden;

  /// Generic message for a missing resource.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that. It may have been removed.'**
  String get failureNotFound;

  /// Generic message for a state conflict.
  ///
  /// In en, this message translates to:
  /// **'Something changed in the meantime. Refresh and try again.'**
  String get failureConflict;

  /// Generic message for content blocked by moderation.
  ///
  /// In en, this message translates to:
  /// **'That message can\'t be sent. Try putting it another way.'**
  String get failureContentBlocked;

  /// Generic message for a rate limit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit for now. Try again later.'**
  String get failureRateLimited;

  /// Generic message for an upstream failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Try again.'**
  String get failureUpstream;

  /// Generic message for a temporarily unavailable service.
  ///
  /// In en, this message translates to:
  /// **'We\'re busy right now. Try again in a moment.'**
  String get failureUnavailable;

  /// Generic message for a network failure.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Sewlect. Check your connection and try again.'**
  String get failureNetwork;

  /// Generic message when polling gave up.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than expected. Check back in a little while.'**
  String get failureTimedOut;

  /// Generic message for an unexpected failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get failureUnexpected;

  /// Toast shown once when the session expires.
  ///
  /// In en, this message translates to:
  /// **'You were signed out. Sign in again.'**
  String get sessionExpiredToast;

  /// Button of an error state that retries the failed load.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get failureRetry;

  /// Announced while an error state retries.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get failureRetrying;

  /// Launch screen button that retries loading the account.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get launchRetry;

  /// Announced while the launch screen retries.
  ///
  /// In en, this message translates to:
  /// **'Trying again'**
  String get launchRetrying;

  /// Tagline under the wordmark on the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Real pieces, cut and matched to you.'**
  String get authTagline;

  /// Label of the email field.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Label of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Accessibility label of the button that reveals the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// Accessibility label of the button that hides the password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Primary button in sign-in mode.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// Announced while signing in.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get authSigningIn;

  /// Primary button in create-account mode.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// Announced while creating the account.
  ///
  /// In en, this message translates to:
  /// **'Creating your account'**
  String get authCreatingAccount;

  /// Link from sign in to create account.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authToCreateAccount;

  /// Link from create account to sign in.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authToSignIn;

  /// Link under the email field when the email already has an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get authSignInInstead;

  /// Email field issue: nothing entered.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get authEmailEmpty;

  /// Email field issue: not an email address.
  ///
  /// In en, this message translates to:
  /// **'Enter a full email address, like name@example.com.'**
  String get authEmailInvalid;

  /// Password field issue: too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get authPasswordTooShort;

  /// Password field issue: longer than 72 bytes.
  ///
  /// In en, this message translates to:
  /// **'That password is too long. Use a shorter one.'**
  String get authPasswordTooLong;

  /// Email field issue when creating an account with a registered email.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get authEmailTaken;

  /// Form notice after a rejected sign-in.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match. Try again.'**
  String get authWrongCredentials;

  /// Form notice after hitting the sign-in rate limit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get authTooManyAttempts;

  /// Overview button that opens the virtual try-on pop-up.
  ///
  /// In en, this message translates to:
  /// **'Try it on'**
  String get tryonTryItOn;

  /// Overview button that opens the outfit editor.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get tryonAdjust;

  /// Overview button while a try-on renders.
  ///
  /// In en, this message translates to:
  /// **'Rendering · {percent} %'**
  String tryonRenderingPercent(int percent);

  /// Button once a try-on render is ready.
  ///
  /// In en, this message translates to:
  /// **'View results'**
  String get tryonViewResults;

  /// Screen reader label while the latest try-on is looked up.
  ///
  /// In en, this message translates to:
  /// **'Checking for a try-on'**
  String get tryonChecking;

  /// Screen reader label of the try-on pop-up.
  ///
  /// In en, this message translates to:
  /// **'Virtual try-on'**
  String get tryonSheetLabel;

  /// Try-on pop-up explanation before starting.
  ///
  /// In en, this message translates to:
  /// **'We\'ll dress your photo in this outfit, one piece at a time. It takes a few minutes; you can close this and keep browsing.'**
  String get tryonIntro;

  /// Remaining try-on renders.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =1{1 of {limit} try-ons left this hour} other{{remaining} of {limit} try-ons left this hour}}'**
  String tryonQuotaLeft(int remaining, int limit);

  /// No renders left, reset time unknown.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all your try-ons for this hour.'**
  String get tryonQuotaUsedUp;

  /// No renders left, with the time the next one becomes available.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used this hour\'s try-ons. More at {time}.'**
  String tryonQuotaUsedUpUntil(String time);

  /// Starts a try-on render.
  ///
  /// In en, this message translates to:
  /// **'Start try-on'**
  String get tryonStart;

  /// Screen reader label while a render is submitted.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get tryonStarting;

  /// Line under the progress bar while rendering.
  ///
  /// In en, this message translates to:
  /// **'This takes a few minutes. You can close this; we\'ll keep going.'**
  String get tryonRenderingHint;

  /// Closes the try-on pop-up.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tryonClose;

  /// Shown when a render finishes while the pop-up is open.
  ///
  /// In en, this message translates to:
  /// **'Your try-on is ready.'**
  String get tryonDone;

  /// Screen reader label of the rendered try-on image.
  ///
  /// In en, this message translates to:
  /// **'You wearing this outfit'**
  String get tryonResultLabel;

  /// Screen reader label of the photo shown for comparison.
  ///
  /// In en, this message translates to:
  /// **'Your front photo'**
  String get tryonPhotoLabel;

  /// Hint under the try-on image.
  ///
  /// In en, this message translates to:
  /// **'Hold to compare'**
  String get tryonHoldToCompare;

  /// The rendered image failed to load.
  ///
  /// In en, this message translates to:
  /// **'The picture couldn\'t be loaded.'**
  String get tryonImageFailed;

  /// Saves the try-on to the device gallery.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get tryonSave;

  /// Screen reader label while saving the image.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get tryonSaving;

  /// Toast after saving a try-on.
  ///
  /// In en, this message translates to:
  /// **'Saved to your gallery'**
  String get tryonSaved;

  /// Toast when saving a try-on fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the image. Check that Sewlect may add photos, then try again.'**
  String get tryonSaveFailed;

  /// Shares the try-on image.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get tryonShare;

  /// Screen reader label while the image is prepared for sharing.
  ///
  /// In en, this message translates to:
  /// **'Preparing to share'**
  String get tryonSharing;

  /// Renders the try-on again.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get tryonRedo;

  /// Redo confirmation when the remaining count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Redo this try-on? It uses one of your try-ons.'**
  String get tryonRedoConfirm;

  /// Redo confirmation with the remaining count.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =1{Redo uses your last try-on left this hour.} other{Redo uses one of your {remaining} try-ons left this hour.}}'**
  String tryonRedoConfirmCount(int remaining);

  /// Cancels the redo confirmation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get tryonCancel;

  /// A render failed.
  ///
  /// In en, this message translates to:
  /// **'That try-on didn\'t work out.'**
  String get tryonFailed;

  /// Retries a failed render.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryonTryAgain;

  /// Status checks keep failing.
  ///
  /// In en, this message translates to:
  /// **'Can\'t check on your try-on right now.'**
  String get tryonPollFailed;

  /// Header of the list of pieces in an outfit.
  ///
  /// In en, this message translates to:
  /// **'The pieces'**
  String get lookPiecesTitle;

  /// Number of pieces in the outfit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String lookPiecesCount(int count);

  /// Header of the outfit's spec sheet.
  ///
  /// In en, this message translates to:
  /// **'The look'**
  String get lookTitle;

  /// Spec row: garment colours.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get lookPalette;

  /// Spec row: materials.
  ///
  /// In en, this message translates to:
  /// **'Fabrics'**
  String get lookFabrics;

  /// Spec row: occasions.
  ///
  /// In en, this message translates to:
  /// **'Wear it for'**
  String get lookWearItFor;

  /// Spec row: seasons.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get lookSeason;

  /// Spec row: formality.
  ///
  /// In en, this message translates to:
  /// **'Dress code'**
  String get lookDressCode;

  /// Spec row: style tags.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get lookStyle;

  /// Screen reader note on a style tag the user prefers.
  ///
  /// In en, this message translates to:
  /// **'Matches your styles'**
  String get lookMatchesStyles;

  /// The outfit costs less than the budget.
  ///
  /// In en, this message translates to:
  /// **'{amount} under your {budget} budget'**
  String lookBudgetUnder(String amount, String budget);

  /// The outfit costs the budget.
  ///
  /// In en, this message translates to:
  /// **'Right on your budget'**
  String get lookBudgetOn;

  /// The outfit costs more than the budget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over your {budget} budget'**
  String lookBudgetOver(String amount, String budget);

  /// Switch: show the garment photos.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get lookHeroPieces;

  /// Switch: show the try-on render.
  ///
  /// In en, this message translates to:
  /// **'On you'**
  String get lookHeroOnYou;

  /// Screen reader label of the price tape.
  ///
  /// In en, this message translates to:
  /// **'Price breakdown: {parts}, total {total}'**
  String lookPriceBreakdown(String parts, String total);

  /// Accessibility label of the button that opens past chats.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get stylistHistory;

  /// Accessibility label of the button that starts a new chat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get stylistNewChat;

  /// Back button on the stylist history and results pages.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get stylistBack;

  /// The stylist's greeting on the start screen.
  ///
  /// In en, this message translates to:
  /// **'Tell me the occasion. I\'ll ask a couple of questions, then find outfits that fit.'**
  String get stylistGreeting;

  /// Starter chip; tapping fills the message field.
  ///
  /// In en, this message translates to:
  /// **'An outfit for a summer wedding'**
  String get stylistStarterWedding;

  /// Starter chip; tapping fills the message field.
  ///
  /// In en, this message translates to:
  /// **'Smart casual for the office'**
  String get stylistStarterOffice;

  /// Starter chip; tapping fills the message field.
  ///
  /// In en, this message translates to:
  /// **'A weekend look under €100'**
  String get stylistStarterWeekend;

  /// Starter chip; tapping fills the message field.
  ///
  /// In en, this message translates to:
  /// **'Something for a graduation'**
  String get stylistStarterGraduation;

  /// Placeholder of the message field.
  ///
  /// In en, this message translates to:
  /// **'Message your stylist…'**
  String get stylistComposerHint;

  /// Screen reader label of the message field.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get stylistFieldLabel;

  /// Accessibility label of the send button.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get stylistSend;

  /// Screen reader label of the send button while a request is running.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get stylistSending;

  /// Screen reader label of the thinking orb while the stylist answers.
  ///
  /// In en, this message translates to:
  /// **'Stylist is typing'**
  String get stylistThinking;

  /// Screen reader label of the message thread.
  ///
  /// In en, this message translates to:
  /// **'Conversation with your stylist'**
  String get stylistThreadLabel;

  /// Line under a message that failed to send.
  ///
  /// In en, this message translates to:
  /// **'Not sent.'**
  String get stylistNotSent;

  /// The message was refused as off topic and not saved.
  ///
  /// In en, this message translates to:
  /// **'I can only help with outfits. Try rephrasing.'**
  String get stylistBlocked;

  /// A request was rate limited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the stylist\'s limit for now. Try again later.'**
  String get stylistLimit;

  /// Starting a chat was rate limited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve started a lot of chats today. Come back tomorrow.'**
  String get stylistDailyChats;

  /// The account's strikes paused the stylist.
  ///
  /// In en, this message translates to:
  /// **'Chat is paused after several off-topic or blocked messages.'**
  String get stylistPaused;

  /// Countdown to the end of a stylist pause, as hours, minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'You can chat again in {time}'**
  String stylistPausedCountdown(String time);

  /// Asks the stylist for a search plan now.
  ///
  /// In en, this message translates to:
  /// **'Make the plan'**
  String get stylistMakePlan;

  /// Counter under the message field near the chat's limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message left in this chat} other{{count} messages left in this chat}}'**
  String stylistTurnsLeft(int count);

  /// Replaces the message field when the chat has no messages left and already has a plan.
  ///
  /// In en, this message translates to:
  /// **'No messages left. Find outfits with the plan above.'**
  String get stylistNoTurnsLeft;

  /// Replaces the message field once the chat is finished.
  ///
  /// In en, this message translates to:
  /// **'This chat is closed. Start a new one with +.'**
  String get stylistClosed;

  /// Overline of the plan card.
  ///
  /// In en, this message translates to:
  /// **'Search plan'**
  String get stylistPlanOverline;

  /// Confirms the plan and starts the search.
  ///
  /// In en, this message translates to:
  /// **'Find outfits'**
  String get stylistFindOutfits;

  /// Dismisses the plan for now and focuses the message field.
  ///
  /// In en, this message translates to:
  /// **'Keep talking'**
  String get stylistKeepTalking;

  /// Screen reader label of Find outfits while confirming.
  ///
  /// In en, this message translates to:
  /// **'Starting the search'**
  String get stylistConfirming;

  /// Mark on the plan that was searched.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stylistPlanConfirmed;

  /// Note on a plan that a later plan replaced.
  ///
  /// In en, this message translates to:
  /// **'Replaced by a newer plan'**
  String get stylistPlanReplaced;

  /// Note on the latest plan when messages came after it.
  ///
  /// In en, this message translates to:
  /// **'The chat has moved on'**
  String get stylistPlanOutdated;

  /// Results card while the search runs.
  ///
  /// In en, this message translates to:
  /// **'Finding outfits… You can leave; they\'ll be here.'**
  String get stylistSearching;

  /// Results card title when the search finished.
  ///
  /// In en, this message translates to:
  /// **'Your outfits are ready'**
  String get stylistResultsReady;

  /// Results card while the finished results load.
  ///
  /// In en, this message translates to:
  /// **'Getting your outfits…'**
  String get stylistResultsLoading;

  /// Opens the results page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{View 1 outfit} other{View {count} outfits}}'**
  String stylistViewOutfits(int count);

  /// Results card when the search failed.
  ///
  /// In en, this message translates to:
  /// **'That search didn\'t work out.'**
  String get stylistSearchFailed;

  /// Starts a new chat after a failed or empty search.
  ///
  /// In en, this message translates to:
  /// **'Start a new chat'**
  String get stylistStartNewChat;

  /// Results card when status checks gave up.
  ///
  /// In en, this message translates to:
  /// **'This search is taking longer than usual.'**
  String get stylistSearchSlow;

  /// Restarts the status checks of a search.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get stylistCheckAgain;

  /// Results card when loading finished results failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the outfits.'**
  String get stylistResultsUnavailable;

  /// The search finished without outfits.
  ///
  /// In en, this message translates to:
  /// **'No outfits matched this plan.'**
  String get stylistNoMatches;

  /// Title of the empty results page.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched'**
  String get stylistNoMatchesTitle;

  /// Results page title when the search has none.
  ///
  /// In en, this message translates to:
  /// **'Your outfits'**
  String get stylistResultsTitle;

  /// Results chip: the search used the user's profile.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get stylistForYou;

  /// Results chip: the search ignored the user's profile.
  ///
  /// In en, this message translates to:
  /// **'For someone else'**
  String get stylistForSomeoneElse;

  /// Number of outfits on the results page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 outfit} other{{count} outfits}}'**
  String stylistOutfitCount(int count);

  /// Expands the plan summary on the results page.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get stylistMore;

  /// Collapses the plan summary on the results page.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get stylistLess;

  /// Title of the chat history page.
  ///
  /// In en, this message translates to:
  /// **'Past chats'**
  String get stylistHistoryTitle;

  /// History row title of a chat that has no plan yet.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get stylistUntitled;

  /// History status: the chat accepts messages.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get stylistStatusOpen;

  /// History status: the search is running.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get stylistStatusSearching;

  /// History status: results are ready.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stylistStatusDone;

  /// History status: the search failed.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t work out'**
  String get stylistStatusFailed;

  /// History date of a chat updated today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get stylistToday;

  /// History date of a chat updated yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get stylistYesterday;

  /// Accessibility label of a history row's delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete chat: {title}'**
  String stylistDelete(String title);

  /// Delete confirmation sheet text.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat? Its results go too.'**
  String get stylistDeleteConfirm;

  /// Confirms deleting a chat.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stylistDeleteAction;

  /// Cancels deleting a chat.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get stylistDeleteKeep;

  /// Toast: a chat cannot be deleted while its search runs.
  ///
  /// In en, this message translates to:
  /// **'This chat is still searching. Delete it when it\'s done.'**
  String get stylistDeleteBusy;

  /// Title of the empty chat history.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get stylistHistoryEmptyTitle;

  /// Text of the empty chat history.
  ///
  /// In en, this message translates to:
  /// **'Your chats with the stylist will be kept here.'**
  String get stylistHistoryEmpty;

  /// Button of the empty chat history.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get stylistStartChat;

  /// Toast on the sign-in page after the account was deleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeletedToast;

  /// Spoken label of the button that opens Settings from Profile.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// Spoken label of the initial in a circle on Profile.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get profileAvatarLabel;

  /// Link shown on Profile when there is no display name.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get profileAddName;

  /// When the account was created.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// Heading of the body photo section.
  ///
  /// In en, this message translates to:
  /// **'Body photos'**
  String get profileBodyPhotos;

  /// Reassurance under the body photo heading.
  ///
  /// In en, this message translates to:
  /// **'Used only for try-on'**
  String get profileBodyPhotosSubtitle;

  /// Name of the front body photo tile.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get profileFrontSlot;

  /// Name of the back body photo tile.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get profileBackSlot;

  /// Caption of the front photo tile.
  ///
  /// In en, this message translates to:
  /// **'Needed for try-on'**
  String get profileFrontCaption;

  /// Caption of the back photo tile when there is a photo.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get profileBackCaption;

  /// Caption of the back photo tile when there is no photo.
  ///
  /// In en, this message translates to:
  /// **'Add back'**
  String get profileAddBack;

  /// Spoken label of the front tile and title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Front photo'**
  String get profileFrontPhotoLabel;

  /// Spoken label of the back tile and title of its sheet.
  ///
  /// In en, this message translates to:
  /// **'Back photo'**
  String get profileBackPhotoLabel;

  /// Spoken while a body photo is being uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get profileUploadingPhoto;

  /// Toast after a body photo was replaced.
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get profilePhotoUpdated;

  /// Warning before the front photo is replaced.
  ///
  /// In en, this message translates to:
  /// **'Your past try-ons stay in your history, but outfits will need a new try-on.'**
  String get profileFrontWarning;

  /// Confirms replacing the front photo.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get profileReplace;

  /// Closes the front photo warning without replacing.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// Heading of the details section on Profile.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileDetailsHeading;

  /// Heading of the preferences section on Profile.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferencesHeading;

  /// Row on Profile and title of its edit page.
  ///
  /// In en, this message translates to:
  /// **'Name and birth date'**
  String get profileDetailsTitle;

  /// Row on Profile and title of its edit page.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get profileMeasurementsTitle;

  /// Row on Profile and title of its edit page.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get profileBudgetTitle;

  /// Row on Profile and title of its edit page.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get profileStylesTitle;

  /// Value of a Profile row with nothing stored.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNotSet;

  /// Height in the measurements line.
  ///
  /// In en, this message translates to:
  /// **'{value} cm'**
  String profileHeightValue(String value);

  /// Weight in the measurements line.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String profileWeightValue(String value);

  /// Foot length in the measurements line.
  ///
  /// In en, this message translates to:
  /// **'{value} cm foot'**
  String profileFootValue(String value);

  /// How many more styles there are than the ones named.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String profileMoreStyles(int count);

  /// Why the catalog row is locked.
  ///
  /// In en, this message translates to:
  /// **'Your catalog was set when you joined and can\'t be changed.'**
  String get profileCatalogNote;

  /// Row that opens the stylist chat history.
  ///
  /// In en, this message translates to:
  /// **'Your stylist chats'**
  String get profileStylistChats;

  /// Button that saves an edit page.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// Spoken while an edit is being saved.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get profileSaving;

  /// Toast after a profile edit was saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSaved;

  /// Spoken label of the back button on an edit page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get profileBack;

  /// Spoken while an edit page loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get profileLoading;

  /// Asked when leaving an edit page with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get profileDiscardTitle;

  /// Leaves the edit page and drops the changes.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get profileDiscard;

  /// Stays on the edit page.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get profileKeepEditing;

  /// Heading of the try-on strip and title of the try-on grid.
  ///
  /// In en, this message translates to:
  /// **'Your try-ons'**
  String get tryonHistoryTitle;

  /// How many try-ons the history holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 try-on} other{{count} try-ons}}'**
  String tryonHistoryCount(int count);

  /// Opens the try-on grid.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get tryonSeeAll;

  /// Title of the empty try-on grid.
  ///
  /// In en, this message translates to:
  /// **'No try-ons yet'**
  String get tryonHistoryEmptyTitle;

  /// Text of the empty try-on strip and grid.
  ///
  /// In en, this message translates to:
  /// **'Your try-ons will appear here.'**
  String get tryonHistoryEmpty;

  /// Button of the empty try-on history; opens the feed.
  ///
  /// In en, this message translates to:
  /// **'Try an outfit on'**
  String get tryonHistoryBrowse;

  /// Spoken while try-ons load.
  ///
  /// In en, this message translates to:
  /// **'Loading your try-ons'**
  String get tryonHistoryLoading;

  /// Spoken label of a try-on tile.
  ///
  /// In en, this message translates to:
  /// **'Try-on from {date}'**
  String tryonFromDate(String date);

  /// Title of the try-on viewer before the date is known.
  ///
  /// In en, this message translates to:
  /// **'Try-on'**
  String get tryonViewerTitle;

  /// Opens the outfit a try-on was made from.
  ///
  /// In en, this message translates to:
  /// **'View outfit'**
  String get tryonViewOutfit;

  /// Title when a try-on can't be found.
  ///
  /// In en, this message translates to:
  /// **'Try-on not found'**
  String get tryonNotFoundTitle;

  /// Text when a try-on can't be found.
  ///
  /// In en, this message translates to:
  /// **'It may no longer be available.'**
  String get tryonNotFound;

  /// Back button of the try-on grid and viewer.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tryonBack;

  /// Title of the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Spoken label of the back button in Settings.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get settingsBack;

  /// Heading of the account section in Settings.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Settings row, page title and button.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// Spoken while the password is being changed.
  ///
  /// In en, this message translates to:
  /// **'Changing password'**
  String get settingsChangingPassword;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsCurrentPassword;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsNewPassword;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get settingsConfirmPassword;

  /// Current password field issue: nothing entered.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get settingsCurrentPasswordEmpty;

  /// The backend refused the current password.
  ///
  /// In en, this message translates to:
  /// **'That\'s not your current password.'**
  String get settingsWrongCurrentPassword;

  /// The confirmation differs from the new password.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get settingsPasswordMismatch;

  /// New password field issue: it equals the current password.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that differs from your current one.'**
  String get settingsPasswordUnchanged;

  /// Warning above the button on the change password page.
  ///
  /// In en, this message translates to:
  /// **'Changing your password signs you out on your other devices.'**
  String get settingsPasswordWarning;

  /// Toast after the password was changed.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices were signed out.'**
  String get settingsPasswordChanged;

  /// Settings row and confirmation button.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// Question of the sign-out confirmation.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Sewlect?'**
  String get settingsSignOutTitle;

  /// Closes a Settings confirmation without acting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// Settings row and the button that deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Spoken while the account is being deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get settingsDeleting;

  /// Title of the account deletion sheet.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteTitle;

  /// What deleting the account removes.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, photos, try‑ons, saved outfits, stylist chats and history. It can\'t be undone.'**
  String get settingsDeleteBody;

  /// The backend refused the password for deleting the account.
  ///
  /// In en, this message translates to:
  /// **'That password isn\'t right.'**
  String get settingsWrongPassword;

  /// App name and version at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'Sewlect {version}'**
  String settingsVersion(String version);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
