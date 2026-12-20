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

  /// Screen reader label of the feed list, which carries the rebuild action.
  ///
  /// In en, this message translates to:
  /// **'Your feed'**
  String get feedListLabel;

  /// Screen reader action that does what pull to refresh does.
  ///
  /// In en, this message translates to:
  /// **'Rebuild your feed'**
  String get feedRebuildAction;

  /// Line under the building-your-feed title.
  ///
  /// In en, this message translates to:
  /// **'Matching pieces to your styles'**
  String get feedBuildingLine;

  /// Empty state when the feed has no outfits.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the rack just yet. Give it another go.'**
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
  /// **'A thread snagged on our side. Try again.'**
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
  /// **'Something came loose. Try again.'**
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

  /// Spoken label of the Profile avatar when it opens the picture options.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get avatarEditLabel;

  /// Title of the sheet with the profile picture options.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get avatarSheetTitle;

  /// Sheet row that opens the camera for a profile picture.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get avatarTakePhoto;

  /// Sheet row that opens the gallery for a profile picture.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get avatarChoosePhoto;

  /// Sheet row that removes the profile picture.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get avatarRemove;

  /// Question shown before the profile picture is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove your profile picture?'**
  String get avatarRemoveTitle;

  /// Button that confirms removing the profile picture.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get avatarRemoveConfirm;

  /// Spoken while the profile picture is uploading or being removed.
  ///
  /// In en, this message translates to:
  /// **'Updating profile picture'**
  String get avatarUpdating;

  /// Toast after a new profile picture was saved.
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated'**
  String get avatarUpdated;

  /// Toast after the profile picture was removed.
  ///
  /// In en, this message translates to:
  /// **'Profile picture removed'**
  String get avatarRemoved;

  /// Title of the page where the profile picture is cropped.
  ///
  /// In en, this message translates to:
  /// **'Adjust your photo'**
  String get avatarCropTitle;

  /// Instruction under the profile picture crop window.
  ///
  /// In en, this message translates to:
  /// **'Drag and pinch to place your face inside the circle.'**
  String get avatarCropHint;

  /// Spoken label of the circular crop window.
  ///
  /// In en, this message translates to:
  /// **'Crop window'**
  String get avatarCropWindowLabel;

  /// Spoken label of the tape ring that shows the crop zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get avatarCropZoomLabel;

  /// Button that crops and uploads the profile picture.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get avatarCropUse;

  /// Button that leaves the crop page without uploading.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get avatarCropCancel;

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

  /// Version line under the app name at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// App name under the mark at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'Sewlect'**
  String get settingsAppName;

  /// Small label above the email at the top of Settings.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get settingsSignedInAs;

  /// Heading of the card with the password row in Settings.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// Spoken while the sign out is in progress.
  ///
  /// In en, this message translates to:
  /// **'Signing out'**
  String get settingsSigningOut;

  /// Quiet line above the delete account button at the end of Settings.
  ///
  /// In en, this message translates to:
  /// **'Want to leave Sewlect for good?'**
  String get settingsDeleteHint;

  /// Chip on a piece whose product has left the catalog.
  ///
  /// In en, this message translates to:
  /// **'No longer available'**
  String get outfitPieceUnavailable;

  /// Settings section title that only admins see.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get settingsAdminSection;

  /// Settings row that opens the admin console.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get settingsAdminConsole;

  /// Screen reader label of the back button on admin pages.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get adminBack;

  /// Title of the admin console overview.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminConsoleTitle;

  /// Shown while an admin page or list is loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get adminLoading;

  /// Dismisses an admin confirmation without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get adminCancel;

  /// Button label while an admin action is in flight.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get adminWorking;

  /// Button label while a job is being started.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get adminStarting;

  /// A whole percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String adminPercent(int percent);

  /// Fetches the next page of an admin list.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get adminLoadMore;

  /// Toast action that takes back an audit decision.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get adminUndo;

  /// An admin action was refused because the queue is full or a service is not configured.
  ///
  /// In en, this message translates to:
  /// **'The server is busy or this isn\'t set up on it. Try again in a moment.'**
  String get adminUnavailable;

  /// Starting a job was refused because a conflicting one is active.
  ///
  /// In en, this message translates to:
  /// **'Another job is already doing this.'**
  String get adminConflict;

  /// Starting a job was refused because this job is in the way.
  ///
  /// In en, this message translates to:
  /// **'A {job} job is already running.'**
  String adminConflictNamed(String job);

  /// Opens the job that is in the way.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get adminConflictOpen;

  /// Console section and chip: product embeddings.
  ///
  /// In en, this message translates to:
  /// **'Embeddings'**
  String get adminSectionEmbeddings;

  /// Console section: the catalog audit.
  ///
  /// In en, this message translates to:
  /// **'Catalog audit'**
  String get adminSectionAudit;

  /// Console section: feed and outfit upkeep.
  ///
  /// In en, this message translates to:
  /// **'Feed and outfits'**
  String get adminSectionFeed;

  /// Console section: the stylist's models.
  ///
  /// In en, this message translates to:
  /// **'Stylist and search'**
  String get adminSectionStylist;

  /// Short chip for the catalog audit section.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get adminChipAudit;

  /// Short chip for the feed section.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get adminChipFeed;

  /// Short chip for the stylist section.
  ///
  /// In en, this message translates to:
  /// **'Stylist'**
  String get adminChipStylist;

  /// Section state while a job runs.
  ///
  /// In en, this message translates to:
  /// **'Running · {percent}%'**
  String adminSectionRunning(int percent);

  /// Section state when nothing is happening.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get adminSectionIdle;

  /// Section state when the latest job stopped short.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get adminSectionAttention;

  /// Section state when one of its jobs can't run on the server.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get adminSectionUnavailable;

  /// Heading of a section's latest jobs.
  ///
  /// In en, this message translates to:
  /// **'Recent jobs'**
  String get adminSectionHistory;

  /// Opens a section's full job history.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get adminShowAll;

  /// Health line: database size, already formatted.
  ///
  /// In en, this message translates to:
  /// **'Database {size} MB'**
  String adminHealthDatabase(String size);

  /// Health line: the cache is reachable.
  ///
  /// In en, this message translates to:
  /// **'Redis up'**
  String get adminHealthRedisUp;

  /// Health line: the cache is not reachable.
  ///
  /// In en, this message translates to:
  /// **'Redis down'**
  String get adminHealthRedisDown;

  /// How much of the catalog has been audited. Numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'Audited {audited} of {auditable}'**
  String adminAudited(String audited, String auditable);

  /// Screen reader label of the audited tape.
  ///
  /// In en, this message translates to:
  /// **'Share of products audited'**
  String get adminAuditedLabel;

  /// Opens the audit review queue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review 1 finding} other{Review {count} findings}}'**
  String adminReviewFindings(int count);

  /// Embeddings section action.
  ///
  /// In en, this message translates to:
  /// **'Embed missing'**
  String get adminStartEmbedMissing;

  /// Embeddings section action.
  ///
  /// In en, this message translates to:
  /// **'Re-embed all'**
  String get adminStartReembedAll;

  /// Audit section action.
  ///
  /// In en, this message translates to:
  /// **'Start an audit'**
  String get adminStartAudit;

  /// Audit section action.
  ///
  /// In en, this message translates to:
  /// **'Apply fixes in bulk'**
  String get adminStartBulkApply;

  /// Why a job can't be started.
  ///
  /// In en, this message translates to:
  /// **'The AI provider\'s key isn\'t set on the server'**
  String get adminUnavailableProvider;

  /// Why a job can't be started, when no better reason is known.
  ///
  /// In en, this message translates to:
  /// **'This job can\'t run on the server right now'**
  String get adminUnavailableOther;

  /// How many products the catalog holds. The count is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String adminCatalogProducts(String count);

  /// Screen reader label of the catalog tape.
  ///
  /// In en, this message translates to:
  /// **'Share of products embedded, missing an embedding, and retired'**
  String get adminCatalogTapeLabel;

  /// Catalog tape legend: products with an embedding.
  ///
  /// In en, this message translates to:
  /// **'Embedded'**
  String get adminTapeEmbedded;

  /// Catalog tape legend: products without an embedding.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get adminTapeMissing;

  /// Catalog tape legend: retired products.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get adminTapeRetired;

  /// Audit section heading for open findings.
  ///
  /// In en, this message translates to:
  /// **'Audit flags'**
  String get adminAuditFlags;

  /// Overview text when no audit is open.
  ///
  /// In en, this message translates to:
  /// **'No open flags.'**
  String get adminNoFlags;

  /// A verdict and how many audits have it.
  ///
  /// In en, this message translates to:
  /// **'{label} {count}'**
  String adminVerdictCount(String label, int count);

  /// Audit verdict: the product should leave the catalog.
  ///
  /// In en, this message translates to:
  /// **'Retire'**
  String get adminVerdictRetire;

  /// Audit verdict: the product has attributes that should change.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get adminVerdictFix;

  /// Audit verdict: something is off and needs a person.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get adminVerdictReview;

  /// Audit verdict: nothing to do.
  ///
  /// In en, this message translates to:
  /// **'Fine'**
  String get adminVerdictOk;

  /// Starts the job that clears cached outfits.
  ///
  /// In en, this message translates to:
  /// **'Clear outfit cache'**
  String get adminActionClearCache;

  /// Starts the job that removes unseen outfits that retired products or the rules rule out from feeds.
  ///
  /// In en, this message translates to:
  /// **'Clean the feed'**
  String get adminActionDropRetired;

  /// Jobs list text when there are none.
  ///
  /// In en, this message translates to:
  /// **'No jobs yet.'**
  String get adminJobsEmpty;

  /// Job type: embeds products that have no embedding.
  ///
  /// In en, this message translates to:
  /// **'Embed missing products'**
  String get adminJobEmbedMissing;

  /// Job type: embeds every product again.
  ///
  /// In en, this message translates to:
  /// **'Re-embed everything'**
  String get adminJobReembedAll;

  /// Job type: checks products with the judge model.
  ///
  /// In en, this message translates to:
  /// **'Catalog audit'**
  String get adminJobCatalogAudit;

  /// Job type: applies many audit fixes at once.
  ///
  /// In en, this message translates to:
  /// **'Apply audit fixes'**
  String get adminJobBulkApply;

  /// Job type: clears cached outfits.
  ///
  /// In en, this message translates to:
  /// **'Clear outfit cache'**
  String get adminJobClearCache;

  /// Job type: removes unseen outfits that retired products or the rules rule out from feeds.
  ///
  /// In en, this message translates to:
  /// **'Clean the feed'**
  String get adminJobDropRetired;

  /// A job type or verdict this app version does not know.
  ///
  /// In en, this message translates to:
  /// **'Other job'**
  String get adminJobUnknown;

  /// Job status: waiting to start.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get adminStatusQueued;

  /// Job status: in progress.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get adminStatusRunning;

  /// Job status: stopping.
  ///
  /// In en, this message translates to:
  /// **'Cancelling'**
  String get adminStatusCancelling;

  /// Job status: finished without a failure.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get adminStatusSucceeded;

  /// Job status: stopped by an error.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get adminStatusFailed;

  /// Job status: stopped by an admin.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get adminStatusCancelled;

  /// Job status: stopped when the server restarted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted'**
  String get adminStatusInterrupted;

  /// Job status this app version does not know.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminStatusUnknown;

  /// How far a job has got. Numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{processed} of {total}'**
  String adminJobProgress(String processed, String total);

  /// Screen reader label of a job's progress tape.
  ///
  /// In en, this message translates to:
  /// **'Job progress'**
  String get adminJobProgressLabel;

  /// How many items of a job failed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String adminJobFailedCount(int count);

  /// How fast a job is moving. The rate is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{rate} a minute'**
  String adminJobRate(String rate);

  /// When a running job should finish. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'done around {time}'**
  String adminJobEta(String time);

  /// When a job started. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String adminJobStartedAt(String time);

  /// When a job finished. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Finished {time}'**
  String adminJobFinishedAt(String time);

  /// When an interrupted job stopped. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Stopped {time}'**
  String adminJobStoppedAt(String time);

  /// When a job failed. The time is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Failed {time}'**
  String adminJobFailedAt(String time);

  /// Title of a single job's page.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get adminJobTitle;

  /// Card title for a job's facts.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get adminJobDetails;

  /// Row label for how many times a job was tried.
  ///
  /// In en, this message translates to:
  /// **'Attempt'**
  String get adminJobAttempt;

  /// Row label for when a job started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get adminJobStarted;

  /// Row label for when a job finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get adminJobFinished;

  /// Row label for when an interrupted job stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get adminJobStopped;

  /// Row label for when a job failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get adminJobFailedLabel;

  /// Card title for a job's latest errors.
  ///
  /// In en, this message translates to:
  /// **'Recent errors'**
  String get adminJobErrors;

  /// The item a job error belongs to.
  ///
  /// In en, this message translates to:
  /// **'Item {id}'**
  String adminJobErrorItem(String id);

  /// Button that stops a job.
  ///
  /// In en, this message translates to:
  /// **'Cancel job'**
  String get adminJobCancel;

  /// Cancel button label while the job is stopping.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get adminJobCancelling;

  /// Title of the confirmation before cancelling a job.
  ///
  /// In en, this message translates to:
  /// **'Cancel this job?'**
  String get adminJobCancelTitle;

  /// Explains what cancelling a job does.
  ///
  /// In en, this message translates to:
  /// **'Work already done stays done. A cancelled job can\'t be resumed.'**
  String get adminJobCancelBody;

  /// Confirms cancelling a job.
  ///
  /// In en, this message translates to:
  /// **'Cancel job'**
  String get adminJobCancelConfirm;

  /// Backs out of cancelling a job.
  ///
  /// In en, this message translates to:
  /// **'Keep running'**
  String get adminJobKeep;

  /// Button that continues an interrupted or failed job.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get adminJobResume;

  /// Resume button label while the job is restarting.
  ///
  /// In en, this message translates to:
  /// **'Resuming…'**
  String get adminJobResuming;

  /// Title of the confirmation before a job starts.
  ///
  /// In en, this message translates to:
  /// **'Start {job}?'**
  String adminJobStartTitle(String job);

  /// Confirms starting a job.
  ///
  /// In en, this message translates to:
  /// **'Yes, start'**
  String get adminJobStartConfirm;

  /// What embedding the missing products does.
  ///
  /// In en, this message translates to:
  /// **'Embeds the products that have no embedding yet. This costs money.'**
  String get adminJobStartEmbedMissingBody;

  /// What re-embedding does.
  ///
  /// In en, this message translates to:
  /// **'Embeds the catalog with {model}. This costs money.'**
  String adminJobStartReembedBody(String model);

  /// What a catalog audit does.
  ///
  /// In en, this message translates to:
  /// **'The judge checks the products. This costs money.'**
  String get adminJobStartAuditBody;

  /// What clearing the outfit cache does.
  ///
  /// In en, this message translates to:
  /// **'The cached outfits are removed for everyone.'**
  String get adminJobStartClearCacheBody;

  /// What cleaning the feed does.
  ///
  /// In en, this message translates to:
  /// **'Removes unseen outfits that have a retired piece, a piece without wear facts, or a combination the rules don\'t allow. Likes, saves and seen outfits stay.'**
  String get adminJobStartDropRetiredBody;

  /// Title of the confirmation before a job resumes.
  ///
  /// In en, this message translates to:
  /// **'Resume {job}?'**
  String adminJobResumeTitle(String job);

  /// What resuming a job does.
  ///
  /// In en, this message translates to:
  /// **'It carries on from where it stopped.'**
  String get adminJobResumeBody;

  /// Confirms resuming a job.
  ///
  /// In en, this message translates to:
  /// **'Yes, resume'**
  String get adminJobResumeConfirm;

  /// Starts the chosen job.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get adminStartButton;

  /// Job parameter: how many items to process at most.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get adminParamLimit;

  /// Hint of the empty limit field: no limit.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminParamLimitHint;

  /// Job parameter: which model to use.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get adminParamModel;

  /// Explains that re-embedding writes to the shadow index.
  ///
  /// In en, this message translates to:
  /// **'Fills the new embedding model\'s shadow index.'**
  String get adminParamModelShadowNote;

  /// Job parameter: the score each audit check must reach.
  ///
  /// In en, this message translates to:
  /// **'Thresholds'**
  String get adminParamThresholds;

  /// Hint of a threshold field showing the server's default.
  ///
  /// In en, this message translates to:
  /// **'Default {value}'**
  String adminParamThresholdDefault(String value);

  /// Error under a threshold field with a bad value.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 0 to 1.'**
  String get adminParamThresholdInvalid;

  /// Job parameter: include products that were audited before.
  ///
  /// In en, this message translates to:
  /// **'Audit already-audited products again'**
  String get adminParamReaudit;

  /// Explains the audit again switch.
  ///
  /// In en, this message translates to:
  /// **'Only products with open findings or an automatic OK are redone. Products you applied, retired or dismissed are never redone. Each one costs another call.'**
  String get adminParamReauditNote;

  /// Job parameter: how sure a fix must be to be applied.
  ///
  /// In en, this message translates to:
  /// **'Minimum confidence'**
  String get adminParamMinConfidence;

  /// Audit check: one item worn as part of an outfit.
  ///
  /// In en, this message translates to:
  /// **'Outfit item'**
  String get adminCheckSingleItem;

  /// Audit check: the name matches the picture.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get adminCheckName;

  /// Audit check and attribute: gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get adminCheckGender;

  /// Audit check and attribute: article type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get adminCheckArticleType;

  /// Audit check and attribute: base colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get adminCheckBaseColour;

  /// Audit check and attribute: usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get adminCheckUsage;

  /// Model role: the stylist chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get adminModelChat;

  /// Model role: the catalog audit's judge.
  ///
  /// In en, this message translates to:
  /// **'Judge'**
  String get adminModelClassifier;

  /// Model role: the embedding model.
  ///
  /// In en, this message translates to:
  /// **'Embedding'**
  String get adminModelEmbedding;

  /// Card title for the safety model.
  ///
  /// In en, this message translates to:
  /// **'Guard'**
  String get adminModelsGuard;

  /// Explains that the guard model is configuration.
  ///
  /// In en, this message translates to:
  /// **'Set on the server. It can\'t be changed here.'**
  String get adminModelsServerSet;

  /// Title of the confirmation before switching a model.
  ///
  /// In en, this message translates to:
  /// **'Switch the {role} model?'**
  String adminModelSwitchTitle(String role);

  /// Explains what switching a model does.
  ///
  /// In en, this message translates to:
  /// **'Everyone will use {model} from now on.'**
  String adminModelSwitchBody(String model);

  /// Confirms switching a model.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get adminModelSwitch;

  /// Card title for the embedding model being filled in beside the live one.
  ///
  /// In en, this message translates to:
  /// **'New embedding model'**
  String get adminShadowHeading;

  /// Shown when there is no shadow embedding model.
  ///
  /// In en, this message translates to:
  /// **'No new embedding model is being filled.'**
  String get adminShadowNone;

  /// How much of the catalog the new model has embedded. Numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} embedded'**
  String adminShadowFill(String filled, String total);

  /// Explains that a roll back is possible.
  ///
  /// In en, this message translates to:
  /// **'The previous model is kept, so this can be rolled back.'**
  String get adminShadowPrevious;

  /// The new model's search index is built.
  ///
  /// In en, this message translates to:
  /// **'Search index ready'**
  String get adminShadowIndexReady;

  /// The new model's search index is not built yet.
  ///
  /// In en, this message translates to:
  /// **'Search index building'**
  String get adminShadowIndexBuilding;

  /// Why Activate is disabled: products are still missing the new embedding.
  ///
  /// In en, this message translates to:
  /// **'Activate once all {total} are embedded'**
  String adminShadowActivateNeedsFill(String total);

  /// Why Activate is disabled: the new model's search index is not ready.
  ///
  /// In en, this message translates to:
  /// **'Activate once the search index is built'**
  String get adminShadowActivateNeedsIndex;

  /// Why Activate is disabled: a job is writing embeddings.
  ///
  /// In en, this message translates to:
  /// **'Activate after the running embedding job'**
  String get adminShadowActivateNeedsJob;

  /// Why Roll back is disabled: products are missing the previous embedding.
  ///
  /// In en, this message translates to:
  /// **'Roll back once all {total} are embedded'**
  String adminShadowRollBackNeedsFill(String total);

  /// Why Roll back is disabled: the previous model's search index is not ready.
  ///
  /// In en, this message translates to:
  /// **'Roll back once the search index is built'**
  String get adminShadowRollBackNeedsIndex;

  /// Why Roll back is disabled: a job is writing embeddings.
  ///
  /// In en, this message translates to:
  /// **'Roll back after the running embedding job'**
  String get adminShadowRollBackNeedsJob;

  /// Makes the new embedding model the live one.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get adminShadowActivate;

  /// Title of the confirmation before activating the new embedding model.
  ///
  /// In en, this message translates to:
  /// **'Switch search to {model}?'**
  String adminShadowActivateTitle(String model);

  /// Explains what activating the new embedding model does.
  ///
  /// In en, this message translates to:
  /// **'Search and outfits start using the new embeddings. You can roll back afterwards.'**
  String get adminShadowActivateBody;

  /// Returns to the previous embedding model.
  ///
  /// In en, this message translates to:
  /// **'Roll back'**
  String get adminShadowRollBack;

  /// Title of the confirmation before rolling back.
  ///
  /// In en, this message translates to:
  /// **'Roll back to the previous model?'**
  String get adminShadowRollBackTitle;

  /// Explains what rolling back does.
  ///
  /// In en, this message translates to:
  /// **'Search goes back to the previous embeddings.'**
  String get adminShadowRollBackBody;

  /// Deletes the new embedding model's embeddings.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get adminShadowDiscard;

  /// Title of the confirmation before discarding the shadow embeddings.
  ///
  /// In en, this message translates to:
  /// **'Discard the new embeddings?'**
  String get adminShadowDiscardTitle;

  /// Explains what discarding does.
  ///
  /// In en, this message translates to:
  /// **'What has been embedded so far is deleted.'**
  String get adminShadowDiscardBody;

  /// Opens the start sheet for re-embedding with another model.
  ///
  /// In en, this message translates to:
  /// **'Fill a new model'**
  String get adminShadowFillNew;

  /// Title of the audit review page.
  ///
  /// In en, this message translates to:
  /// **'Catalog audit'**
  String get adminAuditTitle;

  /// Segment of the audit page: audits waiting for a decision.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get adminAuditQueue;

  /// Segment of the audit page: audits already decided.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get adminAuditReviewedTab;

  /// How many audits are waiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to review} =1{1 audit to review} other{{count} audits to review}}'**
  String adminAuditCount(int count);

  /// Audit filter chip: every verdict.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminAuditAllVerdicts;

  /// Audit filter chip: every outfit role.
  ///
  /// In en, this message translates to:
  /// **'Any piece'**
  String get adminAuditAllRoles;

  /// Shown when the audit queue is empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to review.'**
  String get adminAuditEmpty;

  /// Shown when no audit has been decided.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been reviewed yet.'**
  String get adminAuditEmptyReviewed;

  /// Screen reader label of the button that opens the bulk apply sheet.
  ///
  /// In en, this message translates to:
  /// **'Apply many fixes'**
  String get adminBulkAction;

  /// Shown behind an audit card swiped right.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get adminAuditSwipeApply;

  /// Shown behind an audit card swiped left.
  ///
  /// In en, this message translates to:
  /// **'Looks fine'**
  String get adminAuditSwipeDismiss;

  /// Title of an audited product with no name.
  ///
  /// In en, this message translates to:
  /// **'Unnamed product'**
  String get adminAuditUnnamed;

  /// Button that shows the audit queue's filters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filters} other{Filters ({count} on)}}'**
  String adminAuditShowFilters(int count);

  /// Button that hides the audit queue's filters.
  ///
  /// In en, this message translates to:
  /// **'Hide filters'**
  String get adminAuditHideFilters;

  /// Drop-down holding the checks that passed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check is fine} other{{count} checks are fine}}'**
  String adminAuditFineChecks(int count);

  /// Heading above an audit's check scores.
  ///
  /// In en, this message translates to:
  /// **'Checks'**
  String get adminAuditChecks;

  /// Expands an audited product's description.
  ///
  /// In en, this message translates to:
  /// **'Show description'**
  String get adminAuditDescriptionMore;

  /// Collapses an audited product's description.
  ///
  /// In en, this message translates to:
  /// **'Hide description'**
  String get adminAuditDescriptionLess;

  /// Why a retire verdict was given.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t something worn as part of an outfit, or it\'s more than one item.'**
  String get adminAuditRetireWhy;

  /// Why a review verdict was given for the name check.
  ///
  /// In en, this message translates to:
  /// **'The name may not match the picture.'**
  String get adminAuditReviewName;

  /// A review verdict without suggested changes.
  ///
  /// In en, this message translates to:
  /// **'No confident fix. Check the flagged values below.'**
  String get adminAuditReviewNoFix;

  /// Applies the audit's enabled changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply 1 change} other{Apply {count} changes}}'**
  String adminAuditApply(int count);

  /// Retires the audited product.
  ///
  /// In en, this message translates to:
  /// **'Retire'**
  String get adminAuditRetire;

  /// Dismisses an audit as a false alarm.
  ///
  /// In en, this message translates to:
  /// **'Looks fine'**
  String get adminAuditLooksFine;

  /// A suggested change's toggle while it is off.
  ///
  /// In en, this message translates to:
  /// **'Use this change'**
  String get adminAuditUseChange;

  /// A suggested change's toggle while it is on.
  ///
  /// In en, this message translates to:
  /// **'Using this change'**
  String get adminAuditUsingChange;

  /// An attribute's value before and after a change.
  ///
  /// In en, this message translates to:
  /// **'{current} → {target}'**
  String adminAuditChange(String current, String target);

  /// An attribute that has no value.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get adminAuditNotSet;

  /// Replaces the confidence when the admin picked another value.
  ///
  /// In en, this message translates to:
  /// **'Edited by you'**
  String get adminAuditEdited;

  /// Screen reader text for a suggestion's confidence.
  ///
  /// In en, this message translates to:
  /// **'{percent}% is the judge\'s confidence'**
  String adminAuditConfidenceLabel(int percent);

  /// How sure the judge is of a suggested value.
  ///
  /// In en, this message translates to:
  /// **'{percent}% sure'**
  String adminAuditConfidence(int percent);

  /// Picks another value for a flagged attribute.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get adminAuditEdit;

  /// The judge chose the current value.
  ///
  /// In en, this message translates to:
  /// **'The judge keeps it, {percent}% sure'**
  String adminAuditKeeps(int percent);

  /// A flagged attribute the judge gave no value for.
  ///
  /// In en, this message translates to:
  /// **'The judge didn\'t suggest a value'**
  String get adminAuditNoSuggestion;

  /// One of the judge's other values, with its probability.
  ///
  /// In en, this message translates to:
  /// **'{value} {percent}%'**
  String adminAuditQuickPick(String value, int percent);

  /// Marks an applied change the admin picked.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get adminAuditByHand;

  /// Under the audited count.
  ///
  /// In en, this message translates to:
  /// **'Only products that can appear in outfits.'**
  String get adminAuditedScope;

  /// The bulk retire job, its button and its sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Retire in bulk'**
  String get adminJobBulkRetire;

  /// What a bulk retire does.
  ///
  /// In en, this message translates to:
  /// **'Retires every open finding whose outfit-item score is at or below this value. Each product can be restored from Reviewed.'**
  String get adminBulkRetireBody;

  /// The highest outfit-item score a bulk retire takes.
  ///
  /// In en, this message translates to:
  /// **'Maximum score'**
  String get adminParamMaxScore;

  /// A maximum score.
  ///
  /// In en, this message translates to:
  /// **'≤ {percent}%'**
  String adminAtMostPercent(int percent);

  /// How many products a bulk retire would take.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String adminBulkRetireCount(int count);

  /// Starts a bulk retire.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Retire 1 product} other{Retire {count} products}}'**
  String adminBulkRetireButton(int count);

  /// No finding scores that low.
  ///
  /// In en, this message translates to:
  /// **'Nothing at or below this score.'**
  String get adminBulkRetireNone;

  /// What confirming a bulk retire does.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product will be retired. It can be restored from Reviewed.} other{{count} products will be retired. Each can be restored from Reviewed.}}'**
  String adminBulkRetireConfirmBody(int count);

  /// What a bulk retire job did.
  ///
  /// In en, this message translates to:
  /// **'{retired} retired · {skipped} skipped'**
  String adminBulkRetireSummary(int retired, int skipped);

  /// Notes that changing the article type moves the product to another role.
  ///
  /// In en, this message translates to:
  /// **'The outfit role follows this change.'**
  String get adminAuditCategoryFollows;

  /// Toast after applying an audit.
  ///
  /// In en, this message translates to:
  /// **'Changes applied'**
  String get adminAuditApplied;

  /// Toast after retiring a product.
  ///
  /// In en, this message translates to:
  /// **'Product retired'**
  String get adminAuditRetired;

  /// Toast after dismissing an audit.
  ///
  /// In en, this message translates to:
  /// **'Marked as fine'**
  String get adminAuditDismissed;

  /// Toast after reverting an applied audit.
  ///
  /// In en, this message translates to:
  /// **'Changes reverted'**
  String get adminAuditReverted;

  /// Toast after reopening a decided audit.
  ///
  /// In en, this message translates to:
  /// **'Back in the queue'**
  String get adminAuditReopened;

  /// Undoes an applied audit.
  ///
  /// In en, this message translates to:
  /// **'Revert changes'**
  String get adminAuditRevert;

  /// Puts a retired or dismissed audit back in the queue.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get adminAuditReopen;

  /// Review status: changes were applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get adminAuditStatusApplied;

  /// Review status: the product was retired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get adminAuditStatusRetired;

  /// Review status: marked as fine.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get adminAuditStatusDismissed;

  /// Review status: waiting for a decision.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get adminAuditStatusOpen;

  /// Title of the sheet that picks a catalog value.
  ///
  /// In en, this message translates to:
  /// **'Pick {attribute}'**
  String adminVocabularyTitle(String attribute);

  /// Hint of the catalog value search field.
  ///
  /// In en, this message translates to:
  /// **'Search values'**
  String get adminVocabularySearch;

  /// Title of the bulk apply sheet.
  ///
  /// In en, this message translates to:
  /// **'Apply many fixes'**
  String get adminBulkTitle;

  /// Explains what bulk applying does.
  ///
  /// In en, this message translates to:
  /// **'Applies every fix at or above this confidence, as one job.'**
  String get adminBulkBody;

  /// What a bulk apply would touch.
  ///
  /// In en, this message translates to:
  /// **'{audits} audits, {changes} changes'**
  String adminBulkCounts(int audits, int changes);

  /// Starts the bulk apply job.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply 1 audit} other{Apply {count} audits}}'**
  String adminBulkApply(int count);

  /// Red note under the bulk apply count when the minimum confidence is below 70%.
  ///
  /// In en, this message translates to:
  /// **'Low-confidence suggestions are often wrong. Check a few in the queue before applying them in bulk.'**
  String get adminBulkLowConfidenceNote;

  /// Shown when no audit is confident enough for a bulk apply.
  ///
  /// In en, this message translates to:
  /// **'Nothing reaches this confidence.'**
  String get adminBulkNone;

  /// Title at the foot of the feed when the server has nothing new to show.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen everything for now'**
  String get feedEndTitle;

  /// Line under the end-of-feed title.
  ///
  /// In en, this message translates to:
  /// **'We\'re styling more looks. Check back in a moment.'**
  String get feedEndBody;

  /// Button at the foot of the feed that asks the server for new looks.
  ///
  /// In en, this message translates to:
  /// **'Look again'**
  String get feedLookAgain;

  /// Screen reader label of the look again button while it loads.
  ///
  /// In en, this message translates to:
  /// **'Looking'**
  String get feedLookingAgain;

  /// Overview button when the account still has its free try-on.
  ///
  /// In en, this message translates to:
  /// **'Try it on · 1 free'**
  String get tryonTryItOnFree;

  /// Second line of the try-on pop-up intro for an account with its free try-on.
  ///
  /// In en, this message translates to:
  /// **'Your first try-on is on us. It only counts if it finishes.'**
  String get tryonFreeNote;

  /// Redo confirmation for an account that still has its free try-on.
  ///
  /// In en, this message translates to:
  /// **'This uses your free try-on.'**
  String get tryonRedoConfirmFree;

  /// Disabled redo row for an account without Premium.
  ///
  /// In en, this message translates to:
  /// **'Redo · Premium'**
  String get tryonRedoLocked;

  /// Title of the try-on pop-up when the account can't render.
  ///
  /// In en, this message translates to:
  /// **'Try-on is a Premium feature'**
  String get tryonLockedTitle;

  /// Explains what Premium unlocks.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your free try-on. Premium lets you see any outfit on you, as often as you like.'**
  String get tryonLockedBody;

  /// How to get Premium. There is no purchase flow.
  ///
  /// In en, this message translates to:
  /// **'Ask the Sewlect team to upgrade your account.'**
  String get tryonLockedAsk;

  /// Small tag beside the name of a Premium account on the profile.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get profilePremiumTag;

  /// Console section and chip: the wear profile of the catalog.
  ///
  /// In en, this message translates to:
  /// **'Outfit facts'**
  String get adminSectionOutfitFacts;

  /// Console section and chip: accounts and their roles.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminSectionUsers;

  /// The pin repair job, its button and its sheet's title.
  ///
  /// In en, this message translates to:
  /// **'Restore ethnic values'**
  String get adminJobPinRepair;

  /// The wear profile job, as it is named in lists and on its page.
  ///
  /// In en, this message translates to:
  /// **'Outfit facts profile'**
  String get adminJobWearProfile;

  /// Outfit facts section action.
  ///
  /// In en, this message translates to:
  /// **'Profile the catalog'**
  String get adminActionWearProfile;

  /// What the pin repair does, in its start sheet.
  ///
  /// In en, this message translates to:
  /// **'Kurtas, sarees, salwars and other traditional pieces are always Ethnic. This puts back the value on every one that lost it, and drops open suggestions to change it.'**
  String get adminPinRepairBody;

  /// Confirmation text of a real pin repair run.
  ///
  /// In en, this message translates to:
  /// **'Ethnic values are put back on the products that lost them.'**
  String get adminJobStartPinRepairBody;

  /// Confirmation text of a pin repair dry run.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes. The job only counts what it would restore.'**
  String get adminJobStartPinRepairDryBody;

  /// What a wear profile run does.
  ///
  /// In en, this message translates to:
  /// **'The outfit facts are worked out for the products. The judge answers what the rules can\'t. This costs money.'**
  String get adminJobStartWearBody;

  /// Job parameter: count what would change without changing it.
  ///
  /// In en, this message translates to:
  /// **'Dry run'**
  String get adminParamDryRun;

  /// Explains the dry run switch.
  ///
  /// In en, this message translates to:
  /// **'Counts what would change, without changing anything.'**
  String get adminParamDryRunNote;

  /// What a pin repair did.
  ///
  /// In en, this message translates to:
  /// **'{restored} restored · {undone} applied fixes undone · {cleared} open findings cleared'**
  String adminPinRepairSummary(int restored, int undone, int cleared);

  /// Prefix of a summary when the job only counted.
  ///
  /// In en, this message translates to:
  /// **'Dry run: {summary}'**
  String adminSummaryDryRun(String summary);

  /// How much of the catalog has outfit facts. Numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'Profiled {profiled} of {profilable}'**
  String adminWearProfiled(String profiled, String profilable);

  /// Screen reader label of the profiled tape.
  ///
  /// In en, this message translates to:
  /// **'Share of products with outfit facts'**
  String get adminWearProfiledLabel;

  /// Under the profiled count.
  ///
  /// In en, this message translates to:
  /// **'Warmth, formality, tradition, pattern, layer and length for every piece that can appear in outfits.'**
  String get adminWearScope;

  /// What a wear profile run did.
  ///
  /// In en, this message translates to:
  /// **'{profiled} profiled · {calls} judge calls'**
  String adminWearSummary(int profiled, int calls);

  /// How one outfit fact was settled across a run.
  ///
  /// In en, this message translates to:
  /// **'{attribute}: {rule} by rule · {keyword} by keyword · {judge} by judge'**
  String adminWearSources(String attribute, int rule, int keyword, int judge);

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get adminWearWarmth;

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Formality'**
  String get adminWearFormality;

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Tradition'**
  String get adminWearTradition;

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get adminWearPattern;

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Layer'**
  String get adminWearLayer;

  /// Outfit fact name.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get adminWearLength;

  /// Hint inside the Users section search field.
  ///
  /// In en, this message translates to:
  /// **'Start of an email address'**
  String get adminUsersSearchHint;

  /// Label of the button that empties the Users search and lists everyone again.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get adminUsersSearchClear;

  /// Label of the Users section search field.
  ///
  /// In en, this message translates to:
  /// **'Search by email'**
  String get adminUsersSearch;

  /// How many accounts match the search.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String adminUsersCount(int count);

  /// Shown when a search finds no account.
  ///
  /// In en, this message translates to:
  /// **'No one with an email starting with “{query}”.'**
  String adminUsersEmpty(String query);

  /// Shown when there are no accounts at all.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet.'**
  String get adminUsersNone;

  /// When an account was created.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String adminUsersJoined(String date);

  /// How many try-ons an account completed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 try-on} other{{count} try-ons}}'**
  String adminUsersTryons(int count);

  /// The account's free try-on is spent.
  ///
  /// In en, this message translates to:
  /// **'free try-on used'**
  String get adminUsersFreeUsed;

  /// The account still has its free try-on.
  ///
  /// In en, this message translates to:
  /// **'free try-on available'**
  String get adminUsersFreeAvailable;

  /// Replaces the role control of an admin or of the person looking.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminUsersAdminTag;

  /// Role segment: an account without Premium.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get adminUsersStandard;

  /// Role segment: an account with Premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get adminUsersPremium;

  /// Screen reader label while a role change is in flight.
  ///
  /// In en, this message translates to:
  /// **'Changing the role'**
  String get adminUsersChanging;

  /// Loads the next accounts.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get adminUsersShowMore;

  /// Confirmation title for granting Premium.
  ///
  /// In en, this message translates to:
  /// **'Make {email} Premium?'**
  String adminUsersMakePremiumTitle(String email);

  /// Confirmation text for granting Premium.
  ///
  /// In en, this message translates to:
  /// **'They can start try-ons right away.'**
  String get adminUsersMakePremiumBody;

  /// Confirmation button for granting Premium.
  ///
  /// In en, this message translates to:
  /// **'Make Premium'**
  String get adminUsersMakePremium;

  /// Confirmation title for removing Premium.
  ///
  /// In en, this message translates to:
  /// **'Remove Premium from {email}?'**
  String adminUsersRemovePremiumTitle(String email);

  /// Confirmation text for removing Premium.
  ///
  /// In en, this message translates to:
  /// **'They keep their past try-ons.'**
  String get adminUsersRemovePremiumBody;

  /// Confirmation button for removing Premium.
  ///
  /// In en, this message translates to:
  /// **'Remove Premium'**
  String get adminUsersRemovePremium;

  /// Toast when the server refuses a role change (409).
  ///
  /// In en, this message translates to:
  /// **'This account\'s role can\'t be changed here.'**
  String get adminUsersRoleConflict;

  /// Label of the switch that makes the feed follow the current season. Selected means on. Short, so it fits the feed header next to the wordmark and the avatar.
  ///
  /// In en, this message translates to:
  /// **'By current season'**
  String get seasonChipLabel;

  /// What a screen reader calls the season switch. It adds on or off by itself.
  ///
  /// In en, this message translates to:
  /// **'Match the current season'**
  String get seasonChipSemantics;

  /// Toast after the season setting is turned on and the feed started again.
  ///
  /// In en, this message translates to:
  /// **'Showing outfits for this season'**
  String get seasonToastOn;

  /// Toast after the season setting is turned off and the feed started again.
  ///
  /// In en, this message translates to:
  /// **'Showing outfits for any season'**
  String get seasonToastOff;

  /// Toast after the season setting is saved but the feed was kept, because the reset limit was spent.
  ///
  /// In en, this message translates to:
  /// **'Saved. New outfits will follow it'**
  String get seasonToastSaved;

  /// Profile preferences row: whether outfits follow the season.
  ///
  /// In en, this message translates to:
  /// **'Match the current season'**
  String get profileSeasonTitle;

  /// Explains the season row on the profile.
  ///
  /// In en, this message translates to:
  /// **'Starting pieces follow the season: warmer in winter, lighter in summer.'**
  String get profileSeasonNote;

  /// Under the search result count when the search was allowed to mix warm and light pieces.
  ///
  /// In en, this message translates to:
  /// **'Mixing warm and light pieces, as you asked'**
  String get feedSearchRelaxedWarmth;

  /// Under the search result count when the search was allowed to mix dressy and casual pieces.
  ///
  /// In en, this message translates to:
  /// **'Mixing dressy and casual pieces, as you asked'**
  String get feedSearchRelaxedFormality;

  /// Under the search result count when the search was allowed to mix both.
  ///
  /// In en, this message translates to:
  /// **'Mixing warmth and formality, as you asked'**
  String get feedSearchRelaxedBoth;

  /// Toast when a swap or an added piece breaks an outfit rule.
  ///
  /// In en, this message translates to:
  /// **'This piece doesn\'t go with the rest of the outfit'**
  String get failureOutfitRuleViolation;

  /// Admin-only button on a piece that opens its wear facts.
  ///
  /// In en, this message translates to:
  /// **'Fix facts'**
  String get wearFactsAction;

  /// Title of the wear facts sheet while the piece loads.
  ///
  /// In en, this message translates to:
  /// **'Fix facts'**
  String get wearFactsTitle;

  /// Main button of the wear facts sheet. It counts the facts changed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save changes} =1{Save 1 change} other{Save {count} changes}}'**
  String wearFactsSave(int count);

  /// Main button of the wear facts sheet while it saves.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get wearFactsSaving;

  /// Toast after the wear facts of a piece were saved.
  ///
  /// In en, this message translates to:
  /// **'Facts saved'**
  String get wearFactsSaved;

  /// When the piece's wear facts were worked out.
  ///
  /// In en, this message translates to:
  /// **'Profiled on {date}'**
  String wearFactsProfiledOn(String date);

  /// Shown when the piece has no wear profile yet.
  ///
  /// In en, this message translates to:
  /// **'Not profiled yet'**
  String get wearFactsNotProfiled;

  /// What a screen reader says for one fact's row: its name, then where the value came from.
  ///
  /// In en, this message translates to:
  /// **'{label}, {source}'**
  String wearFactGroupLabel(String label, String source);

  /// Tag: the value was set by a rule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get wearSourceRule;

  /// Tag: the value was set by a keyword in the description.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get wearSourceKeyword;

  /// Tag: the value came from the judge, with its confidence.
  ///
  /// In en, this message translates to:
  /// **'Judge · {percent}%'**
  String wearSourceJudge(int percent);

  /// Tag: the value came from the judge, with no confidence known.
  ///
  /// In en, this message translates to:
  /// **'Judge'**
  String get wearSourceJudgeBare;

  /// Tag: the value was set by hand, or is about to be.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wearSourceManual;

  /// Read after a fact's name.
  ///
  /// In en, this message translates to:
  /// **'from a rule'**
  String get wearSpokenRule;

  /// Read after a fact's name.
  ///
  /// In en, this message translates to:
  /// **'from a keyword'**
  String get wearSpokenKeyword;

  /// Read after a fact's name.
  ///
  /// In en, this message translates to:
  /// **'from the judge, {percent}%'**
  String wearSpokenJudge(int percent);

  /// Read after a fact's name.
  ///
  /// In en, this message translates to:
  /// **'from the judge'**
  String get wearSpokenJudgeBare;

  /// Read after a fact's name.
  ///
  /// In en, this message translates to:
  /// **'set by hand'**
  String get wearSpokenManual;

  /// Read after a fact's name when a new value is picked.
  ///
  /// In en, this message translates to:
  /// **'changed by hand, not saved yet'**
  String get wearSpokenPending;

  /// Warmth value.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get wearValueLight;

  /// Warmth value.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get wearValueMedium;

  /// Warmth value.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get wearValueHeavy;

  /// Warmth value of an accessory: it goes in any weather.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get wearValueAny;

  /// Formality value.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get wearValueActive;

  /// Formality value.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get wearValueCasual;

  /// Formality value.
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get wearValueSmart;

  /// Formality value.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get wearValueFormal;

  /// Tradition value.
  ///
  /// In en, this message translates to:
  /// **'Western'**
  String get wearValueWestern;

  /// Tradition value.
  ///
  /// In en, this message translates to:
  /// **'Ethnic'**
  String get wearValueEthnic;

  /// Tradition value.
  ///
  /// In en, this message translates to:
  /// **'Universal'**
  String get wearValueUniversal;

  /// Pattern value.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get wearValuePlain;

  /// Pattern value.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get wearValueSubtle;

  /// Pattern value.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get wearValueBold;

  /// Layer value of a top that goes under others.
  ///
  /// In en, this message translates to:
  /// **'Tee or vest top'**
  String get wearValueUnderlayer;

  /// Layer value of a collared top.
  ///
  /// In en, this message translates to:
  /// **'Shirt or blouse'**
  String get wearValueCollared;

  /// Layer value of a bulky top.
  ///
  /// In en, this message translates to:
  /// **'Sweater or kurta'**
  String get wearValueBulky;

  /// Layer value of outerwear worn open.
  ///
  /// In en, this message translates to:
  /// **'Open jacket'**
  String get wearValueOpen;

  /// Layer value of a vest.
  ///
  /// In en, this message translates to:
  /// **'Vest'**
  String get wearValueVest;

  /// Layer value of hooded outerwear.
  ///
  /// In en, this message translates to:
  /// **'Hooded'**
  String get wearValueHooded;

  /// Layer value of a coat.
  ///
  /// In en, this message translates to:
  /// **'Coat'**
  String get wearValueCoat;

  /// Length value.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get wearValueShort;

  /// Length value.
  ///
  /// In en, this message translates to:
  /// **'Knee'**
  String get wearValueKnee;

  /// Length value.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get wearValueLong;

  /// Job parameter: which pieces the wear profile covers.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get adminParamMode;

  /// Wear profile mode: pieces not profiled yet.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get wearModeNew;

  /// Wear profile mode: the rules again, no judge.
  ///
  /// In en, this message translates to:
  /// **'Rules only'**
  String get wearModeRules;

  /// Wear profile mode: every piece again, with the judge.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get wearModeAll;

  /// Explains the New mode.
  ///
  /// In en, this message translates to:
  /// **'Profiles pieces that aren\'t done yet.'**
  String get wearModeNewNote;

  /// Explains the Rules only mode.
  ///
  /// In en, this message translates to:
  /// **'Re-applies the rules to profiled pieces. Free: no judge calls. Values from the judge or set by hand stay.'**
  String get wearModeRulesNote;

  /// Explains the Everything mode, which costs money.
  ///
  /// In en, this message translates to:
  /// **'Profiles every piece again with the judge. Values set by hand stay. Each piece costs another call.'**
  String get wearModeAllNote;

  /// What a rules only wear profile run does.
  ///
  /// In en, this message translates to:
  /// **'The rules are applied again to the profiled pieces. Nothing is sent to the judge.'**
  String get adminJobStartWearRulesBody;

  /// Job type: scores existing outfits again with the current score.
  ///
  /// In en, this message translates to:
  /// **'Re-score outfits'**
  String get adminJobRescore;

  /// Starts the job that scores existing outfits again.
  ///
  /// In en, this message translates to:
  /// **'Re-score outfits'**
  String get adminActionRescore;

  /// What re-scoring outfits does.
  ///
  /// In en, this message translates to:
  /// **'Re-scores existing outfits with the new score. The feed order doesn\'t change.'**
  String get adminJobStartRescoreBody;

  /// Job details: outfits scored again.
  ///
  /// In en, this message translates to:
  /// **'Re-scored'**
  String get adminSummaryRescored;

  /// Job details: outfits the re-score left out because a piece has no wear facts.
  ///
  /// In en, this message translates to:
  /// **'Skipped (piece without facts)'**
  String get adminSummarySkippedNoFacts;

  /// Job details: feed entries the cleanup removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get adminSummaryRemoved;

  /// Job details: entries removed for a retired piece.
  ///
  /// In en, this message translates to:
  /// **'Retired piece'**
  String get adminSummaryRetiredPiece;

  /// Job details: entries removed for a piece without wear facts.
  ///
  /// In en, this message translates to:
  /// **'No wear facts'**
  String get adminSummaryNoWearFacts;

  /// Job details: entries removed for a combination the rules don't allow.
  ///
  /// In en, this message translates to:
  /// **'Breaks a rule'**
  String get adminSummaryBreaksRule;

  /// Job details: products whose wear facts changed in a rules only run.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get adminSummaryChanged;

  /// Under the profiled count: which pieces are counted.
  ///
  /// In en, this message translates to:
  /// **'Only pieces the audit has passed'**
  String get adminWearAuditNote;

  /// Chip on a feed card: the outfit comes from the person's own styles.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedSourceForYou;

  /// Chip on a feed card: the outfit comes from styles the person didn't pick.
  ///
  /// In en, this message translates to:
  /// **'New styles'**
  String get feedSourceNewStyles;

  /// Chip on a feed card: other people liked the outfit.
  ///
  /// In en, this message translates to:
  /// **'Liked by others'**
  String get feedSourceLikedByOthers;

  /// What a screen reader says for a feed card that has a source: the source first, then the usual summary.
  ///
  /// In en, this message translates to:
  /// **'{source}. {summary}'**
  String feedCardWithSource(String source, String summary);

  /// Toast after the budget was saved and the unseen feed started again.
  ///
  /// In en, this message translates to:
  /// **'Your feed will follow your new budget'**
  String get profileBudgetFeedRestarted;

  /// Toast after the budget was saved but the feed was kept.
  ///
  /// In en, this message translates to:
  /// **'Saved. New outfits will follow your new budget'**
  String get profileBudgetFeedLater;

  /// Toast after the styles were saved and the unseen feed started again.
  ///
  /// In en, this message translates to:
  /// **'Your feed will follow your new styles'**
  String get profileStylesFeedRestarted;

  /// Second line of the building view, shown when the wait is longer than a few seconds.
  ///
  /// In en, this message translates to:
  /// **'Almost there. Picking pieces that go together.'**
  String get feedBuildingHint;

  /// Console, Feed and outfits: how many outfits the Liked by others mix can draw on.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 popular outfit (2+ likes in 30 days)} other{{formatted} popular outfits (2+ likes in 30 days)}}'**
  String adminPopularOutfits(int count, String formatted);

  /// After the popular count: when it was counted.
  ///
  /// In en, this message translates to:
  /// **'· refreshed {when}'**
  String adminPopularityRefreshed(String when);

  /// Console, Feed and outfits: the popular outfits haven't been counted yet.
  ///
  /// In en, this message translates to:
  /// **'Popularity not counted yet'**
  String get adminPopularityPending;

  /// Joins short facts on one line, such as a price and a garment role, or a date and a count.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get listSeparator;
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
