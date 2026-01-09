import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('id'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PlateMate'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Eat Smarter, Live Better with AI'**
  String get appTagline;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Your AI-powered nutrition companion for healthier eating'**
  String get appDescription;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @goalLoseWeight.
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get goalLoseWeight;

  /// No description provided for @goalMaintainWeight.
  ///
  /// In en, this message translates to:
  /// **'Maintain Weight'**
  String get goalMaintainWeight;

  /// No description provided for @goalGainWeight.
  ///
  /// In en, this message translates to:
  /// **'Gain Weight'**
  String get goalGainWeight;

  /// No description provided for @btnContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get btnContinue;

  /// No description provided for @btnNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get btnNext;

  /// No description provided for @btnBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get btnBack;

  /// No description provided for @btnSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get btnSave;

  /// No description provided for @btnCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get btnCancel;

  /// No description provided for @btnDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get btnDelete;

  /// No description provided for @btnEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get btnEdit;

  /// No description provided for @btnConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get btnConfirm;

  /// No description provided for @btnSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get btnSubmit;

  /// No description provided for @btnRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get btnRetry;

  /// No description provided for @btnDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get btnDone;

  /// No description provided for @btnSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get btnSkip;

  /// No description provided for @btnOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get btnOk;

  /// No description provided for @btnYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get btnYes;

  /// No description provided for @btnNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get btnNo;

  /// No description provided for @btnClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get btnClose;

  /// No description provided for @btnLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get btnLogout;

  /// No description provided for @btnLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get btnLogin;

  /// No description provided for @btnSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get btnSignUp;

  /// No description provided for @labelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get labelName;

  /// No description provided for @labelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get labelEmail;

  /// No description provided for @labelPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get labelPassword;

  /// No description provided for @labelConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get labelConfirmPassword;

  /// No description provided for @labelAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get labelAge;

  /// No description provided for @labelGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get labelGender;

  /// No description provided for @labelHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get labelHeight;

  /// No description provided for @labelWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get labelWeight;

  /// No description provided for @labelGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get labelGoal;

  /// No description provided for @labelCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get labelCalories;

  /// No description provided for @labelProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get labelProtein;

  /// No description provided for @labelCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get labelCarbs;

  /// No description provided for @labelFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get labelFat;

  /// No description provided for @labelFiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get labelFiber;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @bmiUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiUnderweight;

  /// No description provided for @bmiNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bmiNormal;

  /// No description provided for @bmiOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiOverweight;

  /// No description provided for @bmiObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiObese;

  /// No description provided for @errorGeneral.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneral;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network connection issue. Check your internet.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error. Try again later.'**
  String get errorServer;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please sign in again.'**
  String get errorAuth;

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input. Please check your data.'**
  String get errorInvalidInput;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorFieldRequired;

  /// No description provided for @errorImagePick.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image.'**
  String get errorImagePick;

  /// No description provided for @errorCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required.'**
  String get errorCameraPermission;

  /// No description provided for @errorGalleryPermission.
  ///
  /// In en, this message translates to:
  /// **'Gallery permission required.'**
  String get errorGalleryPermission;

  /// No description provided for @successSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully.'**
  String get successSaved;

  /// No description provided for @successUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully.'**
  String get successUpdated;

  /// No description provided for @successDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully.'**
  String get successDeleted;

  /// No description provided for @successLogin.
  ///
  /// In en, this message translates to:
  /// **'Login successful.'**
  String get successLogin;

  /// No description provided for @successSignUp.
  ///
  /// In en, this message translates to:
  /// **'Registration successful.'**
  String get successSignUp;

  /// No description provided for @successLogout.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully.'**
  String get successLogout;

  /// No description provided for @loadingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get loadingPleaseWait;

  /// No description provided for @loadingData.
  ///
  /// In en, this message translates to:
  /// **'Loading data...'**
  String get loadingData;

  /// No description provided for @loadingImage.
  ///
  /// In en, this message translates to:
  /// **'Loading image...'**
  String get loadingImage;

  /// No description provided for @loadingAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing food...'**
  String get loadingAnalyzing;

  /// No description provided for @loadingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get loadingProcessing;

  /// No description provided for @emptyNoData.
  ///
  /// In en, this message translates to:
  /// **'No data.'**
  String get emptyNoData;

  /// No description provided for @emptyNoMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals yet.'**
  String get emptyNoMeals;

  /// No description provided for @emptyNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No history yet.'**
  String get emptyNoHistory;

  /// No description provided for @emptyNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications.'**
  String get emptyNoNotifications;

  /// No description provided for @dialogConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get dialogConfirmation;

  /// No description provided for @dialogError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get dialogError;

  /// No description provided for @dialogSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get dialogSuccess;

  /// No description provided for @dialogWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get dialogWarning;

  /// No description provided for @dialogInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get dialogInfo;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get unitCm;

  /// No description provided for @unitCal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get unitCal;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitGram;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get unitYears;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navHistory;

  /// No description provided for @navPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get navPremium;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @profilePersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get profilePersonalInfo;

  /// No description provided for @profileHealthData.
  ///
  /// In en, this message translates to:
  /// **'Health Data'**
  String get profileHealthData;

  /// No description provided for @profileGoals.
  ///
  /// In en, this message translates to:
  /// **'Health Goals'**
  String get profileGoals;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get profilePrivacy;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileAbout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get settingsTerms;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to PlateMate'**
  String get onboardingWelcome;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Scan Your Food'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your food and get instant nutrition info'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Track Daily Calories'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Monitor your daily calorie and nutrition intake'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Reach Your Health Goals'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Get personalized recommendations to reach your goals'**
  String get onboardingDesc3;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Food'**
  String get scanTitle;

  /// No description provided for @scanInstruction.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or pick from gallery'**
  String get scanInstruction;

  /// No description provided for @scanTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get scanTakePhoto;

  /// No description provided for @scanFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get scanFromGallery;

  /// No description provided for @scanAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your food...'**
  String get scanAnalyzing;

  /// No description provided for @scanResult.
  ///
  /// In en, this message translates to:
  /// **'Analysis Result'**
  String get scanResult;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get confirmDelete;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get confirmLogout;

  /// No description provided for @confirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel?'**
  String get confirmCancel;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@email.com'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordHint;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your healthy journey'**
  String get registerSubtitle;

  /// No description provided for @errorConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password cannot be empty.'**
  String get errorConfirmPasswordRequired;

  /// No description provided for @onboardingStartNow.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStartNow;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get onboardingNameHint;

  /// No description provided for @onboardingGenderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your gender?'**
  String get onboardingGenderTitle;

  /// No description provided for @onboardingAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get onboardingAgeTitle;

  /// No description provided for @onboardingAgeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get onboardingAgeHint;

  /// No description provided for @onboardingAgeNote.
  ///
  /// In en, this message translates to:
  /// **'Age must be between {min}-{max} years'**
  String onboardingAgeNote(int min, int max);

  /// No description provided for @onboardingWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your weight?'**
  String get onboardingWeightTitle;

  /// No description provided for @onboardingWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter weight'**
  String get onboardingWeightHint;

  /// No description provided for @onboardingWeightNote.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between {min}-{max} kg'**
  String onboardingWeightNote(int min, int max);

  /// No description provided for @onboardingHeightTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your height?'**
  String get onboardingHeightTitle;

  /// No description provided for @onboardingHeightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter height'**
  String get onboardingHeightHint;

  /// No description provided for @onboardingHeightNote.
  ///
  /// In en, this message translates to:
  /// **'Height must be between {min}-{max} cm'**
  String onboardingHeightNote(int min, int max);

  /// No description provided for @onboardingActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'How active are you?'**
  String get onboardingActivityTitle;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your goal?'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation Result'**
  String get onboardingSummaryTitle;

  /// No description provided for @onboardingSummaryProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get onboardingSummaryProfileTitle;

  /// No description provided for @onboardingSummaryName.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String onboardingSummaryName(Object name);

  /// No description provided for @onboardingSummaryGender.
  ///
  /// In en, this message translates to:
  /// **'Gender: {gender}'**
  String onboardingSummaryGender(Object gender);

  /// No description provided for @onboardingSummaryAge.
  ///
  /// In en, this message translates to:
  /// **'Age: {age} years'**
  String onboardingSummaryAge(int age);

  /// No description provided for @onboardingSummaryWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight: {weight} kg'**
  String onboardingSummaryWeight(num weight);

  /// No description provided for @onboardingSummaryHeight.
  ///
  /// In en, this message translates to:
  /// **'Height: {height} cm'**
  String onboardingSummaryHeight(num height);

  /// No description provided for @onboardingSummaryBmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Body Mass Index (BMI)'**
  String get onboardingSummaryBmiTitle;

  /// No description provided for @onboardingSummaryBmiValue.
  ///
  /// In en, this message translates to:
  /// **'BMI: {value}'**
  String onboardingSummaryBmiValue(num value);

  /// No description provided for @onboardingSummaryBmiCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String onboardingSummaryBmiCategory(Object category);

  /// No description provided for @onboardingSummaryMetabolismTitle.
  ///
  /// In en, this message translates to:
  /// **'Metabolism'**
  String get onboardingSummaryMetabolismTitle;

  /// No description provided for @onboardingSummaryBmr.
  ///
  /// In en, this message translates to:
  /// **'BMR: {value} kcal/day'**
  String onboardingSummaryBmr(num value);

  /// No description provided for @onboardingSummaryTdee.
  ///
  /// In en, this message translates to:
  /// **'TDEE: {value} kcal/day'**
  String onboardingSummaryTdee(num value);

  /// No description provided for @onboardingSummaryGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Target'**
  String get onboardingSummaryGoalTitle;

  /// No description provided for @onboardingSummaryGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}'**
  String onboardingSummaryGoal(Object goal);

  /// No description provided for @onboardingSummaryCalories.
  ///
  /// In en, this message translates to:
  /// **'Calorie Target: {value} kcal/day'**
  String onboardingSummaryCalories(num value);

  /// No description provided for @onboardingSummaryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Complete the previous steps to see the results.'**
  String get onboardingSummaryPlaceholder;

  /// No description provided for @onboardingErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found. Please sign in again.'**
  String get onboardingErrorUserNotFound;

  /// No description provided for @onboardingErrorIncompleteData.
  ///
  /// In en, this message translates to:
  /// **'Incomplete data. Please finish all steps.'**
  String get onboardingErrorIncompleteData;

  /// No description provided for @onboardingErrorSaveProfileFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile. Please try again.'**
  String get onboardingErrorSaveProfileFailed;

  /// No description provided for @activitySedentaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get activitySedentaryLabel;

  /// No description provided for @activityLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Lightly Active'**
  String get activityLightLabel;

  /// No description provided for @activityModerateLabel.
  ///
  /// In en, this message translates to:
  /// **'Moderately Active'**
  String get activityModerateLabel;

  /// No description provided for @activityActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activityActiveLabel;

  /// No description provided for @activityVeryActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Very Active'**
  String get activityVeryActiveLabel;

  /// No description provided for @activitySedentaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Little or no exercise'**
  String get activitySedentaryDesc;

  /// No description provided for @activityLightDesc.
  ///
  /// In en, this message translates to:
  /// **'Exercise 1-2 times per week'**
  String get activityLightDesc;

  /// No description provided for @activityModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'Exercise 3-5 times per week'**
  String get activityModerateDesc;

  /// No description provided for @activityActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Exercise 6-7 times per week'**
  String get activityActiveDesc;

  /// No description provided for @activityVeryActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Intense exercise daily'**
  String get activityVeryActiveDesc;

  /// No description provided for @goalLoseDesc.
  ///
  /// In en, this message translates to:
  /// **'500 calorie deficit per day'**
  String get goalLoseDesc;

  /// No description provided for @goalMaintainDesc.
  ///
  /// In en, this message translates to:
  /// **'Maintain daily calories'**
  String get goalMaintainDesc;

  /// No description provided for @goalGainDesc.
  ///
  /// In en, this message translates to:
  /// **'500 calorie surplus per day'**
  String get goalGainDesc;

  /// No description provided for @addFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Food'**
  String get addFoodTitle;

  /// No description provided for @addFoodTabAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get addFoodTabAi;

  /// No description provided for @addFoodTabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get addFoodTabSearch;

  /// No description provided for @addFoodTabManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get addFoodTabManual;

  /// No description provided for @addFoodTabPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get addFoodTabPhoto;

  /// No description provided for @addFoodAiInfo.
  ///
  /// In en, this message translates to:
  /// **'Describe your food and AI will estimate its nutrition'**
  String get addFoodAiInfo;

  /// No description provided for @addFoodAiHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Fried rice 1 plate, sweet iced tea'**
  String get addFoodAiHint;

  /// No description provided for @addFoodEstimateButton.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get addFoodEstimateButton;

  /// No description provided for @addFoodAiEmptyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter a food description for AI estimation'**
  String get addFoodAiEmptyPrompt;

  /// No description provided for @addFoodPhotoInfo.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your food and AI will estimate its nutrition'**
  String get addFoodPhotoInfo;

  /// No description provided for @addFoodSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select Photo'**
  String get addFoodSelectPhoto;

  /// No description provided for @addFoodTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get addFoodTakePhoto;

  /// No description provided for @addFoodPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Add a food description for better accuracy (optional)'**
  String get addFoodPhotoHint;

  /// No description provided for @addFoodPhotoEmptyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Take or select a food photo'**
  String get addFoodPhotoEmptyPrompt;

  /// No description provided for @addFoodAnalyzePhoto.
  ///
  /// In en, this message translates to:
  /// **'Analyze Photo'**
  String get addFoodAnalyzePhoto;

  /// No description provided for @noFoodDetected.
  ///
  /// In en, this message translates to:
  /// **'No food detected. Please try a clearer photo.'**
  String get noFoodDetected;

  /// No description provided for @photoAnalysisSuccess.
  ///
  /// In en, this message translates to:
  /// **'Food analysis successful'**
  String get photoAnalysisSuccess;

  /// No description provided for @premiumPhotoLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo Analysis is Premium'**
  String get premiumPhotoLockTitle;

  /// No description provided for @premiumPhotoLockMessage.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium to unlock AI-powered food photo scanning'**
  String get premiumPhotoLockMessage;

  /// No description provided for @premiumPhotoLockUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get premiumPhotoLockUpgrade;

  /// No description provided for @premiumPhotoFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Photo Analysis'**
  String get premiumPhotoFeatureTitle;

  /// No description provided for @premiumPhotoFeatureDesc.
  ///
  /// In en, this message translates to:
  /// **'AI photo scanning to identify and analyze food from images.'**
  String get premiumPhotoFeatureDesc;

  /// No description provided for @premiumPhotoUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Unlock all premium features including photo analysis'**
  String get premiumPhotoUnlockAll;

  /// No description provided for @addFoodSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search food...'**
  String get addFoodSearchHint;

  /// No description provided for @addFoodSelectMultiple.
  ///
  /// In en, this message translates to:
  /// **'Select multiple'**
  String get addFoodSelectMultiple;

  /// No description provided for @addFoodSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'({count})'**
  String addFoodSelectedCount(int count);

  /// No description provided for @manualFoodNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Food Name *'**
  String get manualFoodNameLabel;

  /// No description provided for @manualFoodNameHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Fried Rice'**
  String get manualFoodNameHint;

  /// No description provided for @manualFoodNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Food name is required'**
  String get manualFoodNameRequired;

  /// No description provided for @manualCaloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal) *'**
  String get manualCaloriesLabel;

  /// No description provided for @manualCaloriesRequired.
  ///
  /// In en, this message translates to:
  /// **'Calories are required'**
  String get manualCaloriesRequired;

  /// No description provided for @manualCaloriesPositive.
  ///
  /// In en, this message translates to:
  /// **'Calories must be a positive number'**
  String get manualCaloriesPositive;

  /// No description provided for @manualProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get manualProteinLabel;

  /// No description provided for @manualProteinPositive.
  ///
  /// In en, this message translates to:
  /// **'Protein must be a positive number'**
  String get manualProteinPositive;

  /// No description provided for @manualCarbsLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get manualCarbsLabel;

  /// No description provided for @manualCarbsPositive.
  ///
  /// In en, this message translates to:
  /// **'Carbs must be a positive number'**
  String get manualCarbsPositive;

  /// No description provided for @manualFatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get manualFatLabel;

  /// No description provided for @manualFatPositive.
  ///
  /// In en, this message translates to:
  /// **'Fat must be a positive number'**
  String get manualFatPositive;

  /// No description provided for @manualAddToList.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get manualAddToList;

  /// No description provided for @manualAddToMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to *'**
  String get manualAddToMealLabel;

  /// No description provided for @saveAllCount.
  ///
  /// In en, this message translates to:
  /// **'Save All ({count})'**
  String saveAllCount(int count);

  /// No description provided for @draftListTitle.
  ///
  /// In en, this message translates to:
  /// **'Food List ({count})'**
  String draftListTitle(int count);

  /// No description provided for @aiResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated Results ({count})'**
  String aiResultsTitle(int count);

  /// No description provided for @addSelectedToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add {count} items to'**
  String addSelectedToMeal(int count);

  /// No description provided for @selectFoodFirst.
  ///
  /// In en, this message translates to:
  /// **'Select food first'**
  String get selectFoodFirst;

  /// No description provided for @addSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Add Selected ({count})'**
  String addSelectedCount(int count);

  /// No description provided for @addToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get addToMeal;

  /// No description provided for @addAllCount.
  ///
  /// In en, this message translates to:
  /// **'Add All ({count})'**
  String addAllCount(int count);

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search food by name or category'**
  String get searchPrompt;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String searchNoResults(Object query);

  /// No description provided for @aiDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 5 characters'**
  String get aiDescriptionMin;

  /// No description provided for @selectMealType.
  ///
  /// In en, this message translates to:
  /// **'Please select a meal type'**
  String get selectMealType;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in'**
  String get loginRequired;

  /// No description provided for @noFoodsToAdd.
  ///
  /// In en, this message translates to:
  /// **'No foods to add'**
  String get noFoodsToAdd;

  /// No description provided for @addFoodLogSuccess.
  ///
  /// In en, this message translates to:
  /// **'Added to food log'**
  String get addFoodLogSuccess;

  /// No description provided for @addFoodLogFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add to log'**
  String get addFoodLogFailed;

  /// No description provided for @errorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'An error occurred: {error}'**
  String errorWithDetails(Object error);

  /// No description provided for @draftInputPending.
  ///
  /// In en, this message translates to:
  /// **'Press \"Add to list\" for the pending input'**
  String get draftInputPending;

  /// No description provided for @draftAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to list'**
  String get draftAdded;

  /// No description provided for @servingSizeSingle.
  ///
  /// In en, this message translates to:
  /// **'1 serving'**
  String get servingSizeSingle;

  /// No description provided for @macroProteinShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get macroProteinShort;

  /// No description provided for @macroCarbsShort.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get macroCarbsShort;

  /// No description provided for @macroFatShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get macroFatShort;

  /// No description provided for @foodDetailServingLabel.
  ///
  /// In en, this message translates to:
  /// **'Serving'**
  String get foodDetailServingLabel;

  /// No description provided for @foodDetailServingUnit.
  ///
  /// In en, this message translates to:
  /// **'serving'**
  String get foodDetailServingUnit;

  /// No description provided for @foodDetailNutritionInfo.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Information'**
  String get foodDetailNutritionInfo;

  /// No description provided for @addToLog.
  ///
  /// In en, this message translates to:
  /// **'Add to Log'**
  String get addToLog;

  /// No description provided for @homeErrorLoadingStats.
  ///
  /// In en, this message translates to:
  /// **'Failed to load stats'**
  String get homeErrorLoadingStats;

  /// No description provided for @homeErrorLoadingFoodLogs.
  ///
  /// In en, this message translates to:
  /// **'Failed to load food logs'**
  String get homeErrorLoadingFoodLogs;

  /// No description provided for @homeGenericUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get homeGenericUser;

  /// No description provided for @homeCalorieLabelOver.
  ///
  /// In en, this message translates to:
  /// **'Over Calories'**
  String get homeCalorieLabelOver;

  /// No description provided for @homeCalorieLabelRemaining.
  ///
  /// In en, this message translates to:
  /// **'Calories Left'**
  String get homeCalorieLabelRemaining;

  /// No description provided for @homeCalorieConsumed.
  ///
  /// In en, this message translates to:
  /// **'Consumed'**
  String get homeCalorieConsumed;

  /// No description provided for @homeCalorieTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get homeCalorieTarget;

  /// No description provided for @homeCalorieOverAmount.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount} kcal'**
  String homeCalorieOverAmount(int amount);

  /// No description provided for @labelCarbsShort.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get labelCarbsShort;

  /// No description provided for @homeWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get homeWaterTitle;

  /// No description provided for @homeWaterCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target} glasses'**
  String homeWaterCount(int current, int target);

  /// No description provided for @homeWaterDecreaseError.
  ///
  /// In en, this message translates to:
  /// **'Failed to reduce water intake'**
  String get homeWaterDecreaseError;

  /// No description provided for @homeWaterIncreaseError.
  ///
  /// In en, this message translates to:
  /// **'Failed to add water intake'**
  String get homeWaterIncreaseError;

  /// No description provided for @homeMealsToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Meals'**
  String get homeMealsToday;

  /// No description provided for @homeNoMealsToday.
  ///
  /// In en, this message translates to:
  /// **'No meals logged today'**
  String get homeNoMealsToday;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesSection;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable daily notifications'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsWaterReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Water reminder'**
  String get settingsWaterReminderTitle;

  /// No description provided for @settingsWaterReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remind daily water target'**
  String get settingsWaterReminderSubtitle;

  /// No description provided for @settingsHapticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHapticsTitle;

  /// No description provided for @settingsHapticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtle feedback on key actions'**
  String get settingsHapticsSubtitle;

  /// No description provided for @settingsProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfileTitle;

  /// No description provided for @settingsProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Back to profile'**
  String get settingsProfileSubtitle;

  /// No description provided for @settingsResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get settingsResetPasswordTitle;

  /// No description provided for @settingsResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send reset email'**
  String get settingsResetPasswordSubtitle;

  /// No description provided for @settingsSignOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this account'**
  String get settingsSignOutSubtitle;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get settingsLanguageIndonesian;

  /// No description provided for @settingsResetPasswordDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get settingsResetPasswordDialogTitle;

  /// No description provided for @settingsResetPasswordSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get settingsResetPasswordSend;

  /// No description provided for @settingsResetPasswordEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Reset email sent. Check your inbox.'**
  String get settingsResetPasswordEmailSent;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsPremiumActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get settingsPremiumActiveTitle;

  /// No description provided for @settingsPremiumUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get settingsPremiumUpgradeTitle;

  /// No description provided for @settingsPremiumActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy all premium features without limits'**
  String get settingsPremiumActiveSubtitle;

  /// No description provided for @settingsPremiumUpgradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock advanced features with no limits'**
  String get settingsPremiumUpgradeSubtitle;

  /// No description provided for @settingsPremiumActiveInfo.
  ///
  /// In en, this message translates to:
  /// **'Premium subscription active'**
  String get settingsPremiumActiveInfo;

  /// No description provided for @settingsPremiumTrialCta.
  ///
  /// In en, this message translates to:
  /// **'Start 14-day free trial'**
  String get settingsPremiumTrialCta;

  /// No description provided for @settingsPremiumBenefitAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI Estimation'**
  String get settingsPremiumBenefitAiTitle;

  /// No description provided for @settingsPremiumBenefitAiDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan food with AI as often as you want'**
  String get settingsPremiumBenefitAiDesc;

  /// No description provided for @settingsPremiumBenefitAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Analytics'**
  String get settingsPremiumBenefitAnalyticsTitle;

  /// No description provided for @settingsPremiumBenefitAnalyticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Detailed health insights with charts and stats'**
  String get settingsPremiumBenefitAnalyticsDesc;

  /// No description provided for @settingsPremiumBenefitMealPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Meal Plans'**
  String get settingsPremiumBenefitMealPlanTitle;

  /// No description provided for @settingsPremiumBenefitMealPlanDesc.
  ///
  /// In en, this message translates to:
  /// **'Create and tailor meal plans to your needs'**
  String get settingsPremiumBenefitMealPlanDesc;

  /// No description provided for @settingsPremiumBenefitExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data (PDF/CSV)'**
  String get settingsPremiumBenefitExportTitle;

  /// No description provided for @settingsPremiumBenefitExportDesc.
  ///
  /// In en, this message translates to:
  /// **'Download your health data in PDF or CSV format'**
  String get settingsPremiumBenefitExportDesc;

  /// No description provided for @profileUpdateWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Weight'**
  String get profileUpdateWeightTitle;

  /// No description provided for @profileUpdateHeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Height'**
  String get profileUpdateHeightTitle;

  /// No description provided for @profileWeightRangeError.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between {min}-{max} kg'**
  String profileWeightRangeError(int min, int max);

  /// No description provided for @profileHeightRangeError.
  ///
  /// In en, this message translates to:
  /// **'Height must be between {min}-{max} cm'**
  String profileHeightRangeError(int min, int max);

  /// No description provided for @profileLoginAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again'**
  String get profileLoginAgain;

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get profileNotFound;

  /// No description provided for @profileSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsTooltip;

  /// No description provided for @profileBmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Body Mass Index (BMI)'**
  String get profileBmiTitle;

  /// No description provided for @profileBodyDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Body Data'**
  String get profileBodyDataTitle;

  /// No description provided for @profileDailyTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Target'**
  String get profileDailyTargetTitle;

  /// No description provided for @profileDailyCaloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Calorie Target'**
  String get profileDailyCaloriesLabel;

  /// No description provided for @profileBmrLabel.
  ///
  /// In en, this message translates to:
  /// **'BMR (Basal Metabolic Rate)'**
  String get profileBmrLabel;

  /// No description provided for @profileTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'TDEE (Total Daily Energy Expenditure)'**
  String get profileTdeeLabel;

  /// No description provided for @profileActivityGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity & Goals'**
  String get profileActivityGoalTitle;

  /// No description provided for @profileActivityLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get profileActivityLevelLabel;

  /// No description provided for @profileFitnessGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Fitness Goal'**
  String get profileFitnessGoalLabel;

  /// No description provided for @profileActivityGoalHint.
  ///
  /// In en, this message translates to:
  /// **'To change activity or goal, please contact admin or redo onboarding'**
  String get profileActivityGoalHint;

  /// No description provided for @errorTitleGeneral.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitleGeneral;

  /// No description provided for @noConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No Connection'**
  String get noConnectionTitle;

  /// No description provided for @serverErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Error'**
  String get serverErrorTitle;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\".\\nTry another keyword.'**
  String emptySearchSubtitle(Object query);

  /// No description provided for @emptyNoConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get emptyNoConnectionTitle;

  /// No description provided for @emptyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get emptyErrorTitle;

  /// No description provided for @emptyNoMealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start logging your meals today to track nutrition.'**
  String get emptyNoMealsSubtitle;

  /// No description provided for @emptyHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your food history will appear here.'**
  String get emptyHistorySubtitle;

  /// No description provided for @emptyAddMealAction.
  ///
  /// In en, this message translates to:
  /// **'Add Food'**
  String get emptyAddMealAction;

  /// No description provided for @mealItemCount.
  ///
  /// In en, this message translates to:
  /// **'- {count} item'**
  String mealItemCount(int count);

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email cannot be empty'**
  String get validationEmailRequired;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get validationPasswordRequired;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty'**
  String get validationNameRequired;

  /// No description provided for @validationValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Value cannot be empty'**
  String get validationValueRequired;

  /// No description provided for @validationValueInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Value must be a number'**
  String get validationValueInvalidNumber;

  /// No description provided for @validationValueMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum value is {min}'**
  String validationValueMin(num min);

  /// No description provided for @validationValueMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum value is {max}'**
  String validationValueMax(num max);

  /// No description provided for @validationAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Age cannot be empty'**
  String get validationAgeRequired;

  /// No description provided for @validationAgeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Age must be a number'**
  String get validationAgeInvalid;

  /// No description provided for @validationAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Age must be between {min}-{max} years'**
  String validationAgeRange(int min, int max);

  /// No description provided for @validationWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Weight cannot be empty'**
  String get validationWeightRequired;

  /// No description provided for @validationWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Weight must be a number'**
  String get validationWeightInvalid;

  /// No description provided for @validationWeightRange.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between {min}-{max} kg'**
  String validationWeightRange(int min, int max);

  /// No description provided for @validationHeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Height cannot be empty'**
  String get validationHeightRequired;

  /// No description provided for @validationHeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Height must be a number'**
  String get validationHeightInvalid;

  /// No description provided for @validationHeightRange.
  ///
  /// In en, this message translates to:
  /// **'Height must be between {min}-{max} cm'**
  String validationHeightRange(int min, int max);

  /// No description provided for @bmiCategoryUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiCategoryUnderweight;

  /// No description provided for @bmiCategoryNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bmiCategoryNormal;

  /// No description provided for @bmiCategoryOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiCategoryOverweight;

  /// No description provided for @bmiCategoryObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiCategoryObese;

  /// No description provided for @bmiUnderweightDesc.
  ///
  /// In en, this message translates to:
  /// **'Your weight is below ideal. Consider increasing your daily calorie intake.'**
  String get bmiUnderweightDesc;

  /// No description provided for @bmiNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'Your weight is ideal. Keep a healthy diet and activity.'**
  String get bmiNormalDesc;

  /// No description provided for @bmiOverweightDesc.
  ///
  /// In en, this message translates to:
  /// **'Your weight is slightly above ideal. Consider reducing calories and increasing activity.'**
  String get bmiOverweightDesc;

  /// No description provided for @bmiObeseDesc.
  ///
  /// In en, this message translates to:
  /// **'Your weight is high. Consider consulting a nutritionist or doctor.'**
  String get bmiObeseDesc;

  /// No description provided for @offlineNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineNoConnection;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineStatus;

  /// No description provided for @connectionWifi.
  ///
  /// In en, this message translates to:
  /// **'WiFi'**
  String get connectionWifi;

  /// No description provided for @connectionMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get connectionMobile;

  /// No description provided for @connectionEthernet.
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get connectionEthernet;

  /// No description provided for @tooltipShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get tooltipShowPassword;

  /// No description provided for @tooltipHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get tooltipHidePassword;

  /// No description provided for @btnGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get btnGoHome;

  /// No description provided for @errorPageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get errorPageNotFoundTitle;

  /// No description provided for @errorPageNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The page you are looking for does not exist.'**
  String get errorPageNotFoundSubtitle;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect. Please try again.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed. Please check your inbox.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Email already registered. Use another email or sign in.'**
  String get errorEmailAlreadyRegistered;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found. Please check your email.'**
  String get errorUserNotFound;

  /// No description provided for @errorPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password is invalid. Minimum 6 characters.'**
  String get errorPasswordInvalid;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment.'**
  String get errorTooManyRequests;

  /// No description provided for @errorDataExists.
  ///
  /// In en, this message translates to:
  /// **'Data already exists. Use different data.'**
  String get errorDataExists;

  /// No description provided for @errorRelatedDataNotFound.
  ///
  /// In en, this message translates to:
  /// **'Related data not found. Please check again.'**
  String get errorRelatedDataNotFound;

  /// No description provided for @errorDataNotFound.
  ///
  /// In en, this message translates to:
  /// **'Data not found.'**
  String get errorDataNotFound;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errorPermissionDenied;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save data. Please try again.'**
  String get errorSaveFailed;

  /// No description provided for @errorRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request was canceled.'**
  String get errorRequestCancelled;

  /// No description provided for @errorInsecureConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection is not secure. Check certificate.'**
  String get errorInsecureConnection;

  /// No description provided for @errorInvalidApiKey.
  ///
  /// In en, this message translates to:
  /// **'Invalid API key. Please check your Spoonacular API key.'**
  String get errorInvalidApiKey;

  /// No description provided for @errorApiQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'API quota exceeded. Please upgrade your Spoonacular plan.'**
  String get errorApiQuotaExceeded;

  /// No description provided for @errorSearchFoodFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to search food: {error}'**
  String errorSearchFoodFailed(Object error);

  /// No description provided for @errorSearchUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error while searching: {error}'**
  String errorSearchUnexpected(Object error);

  /// No description provided for @errorFoodDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to get food details: {error}'**
  String errorFoodDetailsFailed(Object error);

  /// No description provided for @errorEstimateFoodFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to estimate food: {error}'**
  String errorEstimateFoodFailed(Object error);

  /// No description provided for @errorUserNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'User not authenticated.'**
  String get errorUserNotAuthenticated;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get analyticsTabSummary;

  /// No description provided for @analyticsTabTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get analyticsTabTrends;

  /// No description provided for @analyticsTabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get analyticsTabInsights;

  /// No description provided for @range7Days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get range7Days;

  /// No description provided for @range30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get range30Days;

  /// No description provided for @range90Days.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get range90Days;

  /// No description provided for @analyticsCaloriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories Overview'**
  String get analyticsCaloriesTitle;

  /// No description provided for @analyticsAvgCalories.
  ///
  /// In en, this message translates to:
  /// **'Average calories'**
  String get analyticsAvgCalories;

  /// No description provided for @analyticsTargetCalories.
  ///
  /// In en, this message translates to:
  /// **'Target: {value} kcal'**
  String analyticsTargetCalories(Object value);

  /// No description provided for @analyticsMacroTitle.
  ///
  /// In en, this message translates to:
  /// **'Macro Balance'**
  String get analyticsMacroTitle;

  /// No description provided for @analyticsWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get analyticsWaterTitle;

  /// No description provided for @analyticsAvgWater.
  ///
  /// In en, this message translates to:
  /// **'Average water'**
  String get analyticsAvgWater;

  /// No description provided for @analyticsTargetWater.
  ///
  /// In en, this message translates to:
  /// **'Target: {value} glasses'**
  String analyticsTargetWater(Object value);

  /// No description provided for @analyticsWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight & BMI'**
  String get analyticsWeightTitle;

  /// No description provided for @analyticsNoWeightLogsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start logging your weight to see trends.'**
  String get analyticsNoWeightLogsSubtitle;

  /// No description provided for @analyticsAddWeight.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get analyticsAddWeight;

  /// No description provided for @analyticsLatestWeight.
  ///
  /// In en, this message translates to:
  /// **'Latest weight'**
  String get analyticsLatestWeight;

  /// No description provided for @analyticsLatestBmi.
  ///
  /// In en, this message translates to:
  /// **'Latest BMI'**
  String get analyticsLatestBmi;

  /// No description provided for @analyticsWeightChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get analyticsWeightChange;

  /// No description provided for @analyticsWeightNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get analyticsWeightNoChange;

  /// No description provided for @analyticsRecentWeights.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get analyticsRecentWeights;

  /// No description provided for @trendCaloriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie trend'**
  String get trendCaloriesTitle;

  /// No description provided for @trendMacroTitle.
  ///
  /// In en, this message translates to:
  /// **'Macro trend'**
  String get trendMacroTitle;

  /// No description provided for @trendWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get trendWeightTitle;

  /// No description provided for @trendBmiTitle.
  ///
  /// In en, this message translates to:
  /// **'BMI trend'**
  String get trendBmiTitle;

  /// No description provided for @emptyNoInsights.
  ///
  /// In en, this message translates to:
  /// **'No insights yet.'**
  String get emptyNoInsights;

  /// No description provided for @analyticsInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get analyticsInsightsTitle;

  /// No description provided for @insightCaloriesOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories often high'**
  String get insightCaloriesOverTitle;

  /// No description provided for @insightCaloriesOverDesc.
  ///
  /// In en, this message translates to:
  /// **'Average intake {value} kcal, above target.'**
  String insightCaloriesOverDesc(Object value);

  /// No description provided for @insightCaloriesUnderTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories often low'**
  String get insightCaloriesUnderTitle;

  /// No description provided for @insightCaloriesUnderDesc.
  ///
  /// In en, this message translates to:
  /// **'Average intake {value} kcal, below target.'**
  String insightCaloriesUnderDesc(Object value);

  /// No description provided for @insightProteinLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Protein is low'**
  String get insightProteinLowTitle;

  /// No description provided for @insightProteinLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Average protein {value} g, below target.'**
  String insightProteinLowDesc(Object value);

  /// No description provided for @insightWaterLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Hydration is low'**
  String get insightWaterLowTitle;

  /// No description provided for @insightWaterLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Average water {value} glasses per day.'**
  String insightWaterLowDesc(Object value);

  /// No description provided for @insightWeightUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight trending up'**
  String get insightWeightUpTitle;

  /// No description provided for @insightWeightUpDesc.
  ///
  /// In en, this message translates to:
  /// **'Weight increased by {value} kg.'**
  String insightWeightUpDesc(Object value);

  /// No description provided for @insightWeightDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight trending down'**
  String get insightWeightDownTitle;

  /// No description provided for @insightWeightDownDesc.
  ///
  /// In en, this message translates to:
  /// **'Weight decreased by {value} kg.'**
  String insightWeightDownDesc(Object value);

  /// No description provided for @weightLogAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get weightLogAddTitle;

  /// No description provided for @weightLogEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit weight'**
  String get weightLogEditTitle;

  /// No description provided for @weightLogInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLogInputLabel;

  /// No description provided for @weightLogInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between {min}-{max} kg'**
  String weightLogInvalidRange(int min, int max);

  /// No description provided for @weightLogNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get weightLogNotesLabel;

  /// No description provided for @weightLogDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String weightLogDateLabel(Object date);

  /// No description provided for @weightLogPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get weightLogPickDate;

  /// No description provided for @unitGlass.
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get unitGlass;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock your nutrition edge'**
  String get premiumHeroTitle;

  /// No description provided for @premiumHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced analytics, smarter AI, and meal planning.'**
  String get premiumHeroSubtitle;

  /// No description provided for @premiumTrialBadge.
  ///
  /// In en, this message translates to:
  /// **'7-day free trial'**
  String get premiumTrialBadge;

  /// No description provided for @premiumActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get premiumActiveLabel;

  /// No description provided for @premiumSectionBenefits.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get premiumSectionBenefits;

  /// No description provided for @premiumBenefitAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics Pro'**
  String get premiumBenefitAnalyticsTitle;

  /// No description provided for @premiumBenefitAnalyticsDesc.
  ///
  /// In en, this message translates to:
  /// **'30/90-day trends, deeper insights, and goals.'**
  String get premiumBenefitAnalyticsDesc;

  /// No description provided for @premiumBenefitAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Pro'**
  String get premiumBenefitAiTitle;

  /// No description provided for @premiumBenefitAiDesc.
  ///
  /// In en, this message translates to:
  /// **'Multi-item estimation with smarter portions.'**
  String get premiumBenefitAiDesc;

  /// No description provided for @premiumBenefitPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo Estimation'**
  String get premiumBenefitPhotoTitle;

  /// No description provided for @premiumBenefitPhotoDesc.
  ///
  /// In en, this message translates to:
  /// **'Estimate calories from a food photo.'**
  String get premiumBenefitPhotoDesc;

  /// No description provided for @premiumBenefitMealPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Planning'**
  String get premiumBenefitMealPlanTitle;

  /// No description provided for @premiumBenefitMealPlanDesc.
  ///
  /// In en, this message translates to:
  /// **'Weekly plans matched to your targets.'**
  String get premiumBenefitMealPlanDesc;

  /// No description provided for @premiumBenefitReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Reminders'**
  String get premiumBenefitReminderTitle;

  /// No description provided for @premiumBenefitReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Flexible reminders for water, meals, and weigh-ins.'**
  String get premiumBenefitReminderDesc;

  /// No description provided for @premiumBenefitProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Tools'**
  String get premiumBenefitProgressTitle;

  /// No description provided for @premiumBenefitProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Detailed BMI and weight trends.'**
  String get premiumBenefitProgressDesc;

  /// No description provided for @premiumSectionPricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get premiumSectionPricing;

  /// No description provided for @premiumPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumPlanMonthly;

  /// No description provided for @premiumPlanYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get premiumPlanYearly;

  /// No description provided for @premiumPriceMonthly.
  ///
  /// In en, this message translates to:
  /// **'\$1.5'**
  String get premiumPriceMonthly;

  /// No description provided for @premiumPriceYearly.
  ///
  /// In en, this message translates to:
  /// **'\$12.57'**
  String get premiumPriceYearly;

  /// No description provided for @premiumPriceYearlyOriginal.
  ///
  /// In en, this message translates to:
  /// **'\$17.96'**
  String get premiumPriceYearlyOriginal;

  /// No description provided for @premiumYearlySavings.
  ///
  /// In en, this message translates to:
  /// **'Save 30%'**
  String get premiumYearlySavings;

  /// No description provided for @premiumCtaStart.
  ///
  /// In en, this message translates to:
  /// **'Start Premium'**
  String get premiumCtaStart;

  /// No description provided for @premiumManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get premiumManage;

  /// No description provided for @premiumCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime. No hidden fees.'**
  String get premiumCancelAnytime;

  /// No description provided for @premiumSectionFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get premiumSectionFaq;

  /// No description provided for @premiumFaqCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel anytime?'**
  String get premiumFaqCancelTitle;

  /// No description provided for @premiumFaqCancelDesc.
  ///
  /// In en, this message translates to:
  /// **'Yes. You can cancel from your store account and keep access until the end of the period.'**
  String get premiumFaqCancelDesc;

  /// No description provided for @premiumFaqFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the free plan still available?'**
  String get premiumFaqFreeTitle;

  /// No description provided for @premiumFaqFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Yes. You can keep using core tracking features for free.'**
  String get premiumFaqFreeDesc;

  /// No description provided for @premiumFaqDiffTitle.
  ///
  /// In en, this message translates to:
  /// **'What makes Premium different?'**
  String get premiumFaqDiffTitle;

  /// No description provided for @premiumFaqDiffDesc.
  ///
  /// In en, this message translates to:
  /// **'Premium unlocks advanced analytics, AI features, and planning tools.'**
  String get premiumFaqDiffDesc;

  /// No description provided for @premiumNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Premium checkout is not available yet.'**
  String get premiumNotAvailable;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Premium is active. Enjoy!'**
  String get premiumPurchaseSuccess;

  /// No description provided for @premiumRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get premiumRestoreSuccess;

  /// No description provided for @premiumPurchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled.'**
  String get premiumPurchaseCancelled;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
