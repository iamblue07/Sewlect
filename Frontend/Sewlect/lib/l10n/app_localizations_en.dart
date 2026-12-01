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
  String get feedTitle => 'Feed';

  @override
  String get stylistTitle => 'Stylist';

  @override
  String get savedTitle => 'Saved';

  @override
  String get profileTitle => 'Profile';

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
  String get onboardingRetry => 'Try again';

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
  String get failureUpstream => 'Something went wrong on our side. Try again.';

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
  String get failureUnexpected => 'Something went wrong. Try again.';

  @override
  String get sessionExpiredToast => 'You were signed out. Sign in again.';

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
}
