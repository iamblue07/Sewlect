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

  /// Title of the Feed page.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feedTitle;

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

  /// Title of the Profile page.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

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

  /// Button that retries loading an onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get onboardingRetry;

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
