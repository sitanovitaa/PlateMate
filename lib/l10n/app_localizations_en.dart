// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PlateMate';

  @override
  String get appTagline => 'Eat Smarter, Live Better with AI';

  @override
  String get appDescription =>
      'Your AI-powered nutrition companion for healthier eating';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get goalLoseWeight => 'Lose Weight';

  @override
  String get goalMaintainWeight => 'Maintain Weight';

  @override
  String get goalGainWeight => 'Gain Weight';

  @override
  String get btnContinue => 'Continue';

  @override
  String get btnNext => 'Next';

  @override
  String get btnBack => 'Back';

  @override
  String get btnSave => 'Save';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnDelete => 'Delete';

  @override
  String get btnEdit => 'Edit';

  @override
  String get btnConfirm => 'Confirm';

  @override
  String get btnSubmit => 'Submit';

  @override
  String get btnRetry => 'Try Again';

  @override
  String get btnDone => 'Done';

  @override
  String get btnSkip => 'Skip';

  @override
  String get btnOk => 'OK';

  @override
  String get btnYes => 'Yes';

  @override
  String get btnNo => 'No';

  @override
  String get btnClose => 'Close';

  @override
  String get btnLogout => 'Sign out';

  @override
  String get btnLogin => 'Log in';

  @override
  String get btnSignUp => 'Sign up';

  @override
  String get labelName => 'Name';

  @override
  String get labelEmail => 'Email';

  @override
  String get labelPassword => 'Password';

  @override
  String get labelConfirmPassword => 'Confirm Password';

  @override
  String get labelAge => 'Age';

  @override
  String get labelGender => 'Gender';

  @override
  String get labelHeight => 'Height';

  @override
  String get labelWeight => 'Weight';

  @override
  String get labelGoal => 'Goal';

  @override
  String get labelCalories => 'Calories';

  @override
  String get labelProtein => 'Protein';

  @override
  String get labelCarbs => 'Carbs';

  @override
  String get labelFat => 'Fat';

  @override
  String get labelFiber => 'Fiber';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get bmiUnderweight => 'Underweight';

  @override
  String get bmiNormal => 'Normal';

  @override
  String get bmiOverweight => 'Overweight';

  @override
  String get bmiObese => 'Obese';

  @override
  String get errorGeneral => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'Network connection issue. Check your internet.';

  @override
  String get errorServer => 'Server error. Try again later.';

  @override
  String get errorAuth => 'Authentication failed. Please sign in again.';

  @override
  String get errorInvalidInput => 'Invalid input. Please check your data.';

  @override
  String get errorEmailInvalid => 'Invalid email format.';

  @override
  String get errorPasswordShort => 'Password must be at least 6 characters.';

  @override
  String get errorPasswordMismatch => 'Passwords do not match.';

  @override
  String get errorFieldRequired => 'This field is required.';

  @override
  String get errorImagePick => 'Failed to pick image.';

  @override
  String get errorCameraPermission => 'Camera permission required.';

  @override
  String get errorGalleryPermission => 'Gallery permission required.';

  @override
  String get successSaved => 'Saved successfully.';

  @override
  String get successUpdated => 'Updated successfully.';

  @override
  String get successDeleted => 'Deleted successfully.';

  @override
  String get successLogin => 'Login successful.';

  @override
  String get successSignUp => 'Registration successful.';

  @override
  String get successLogout => 'Signed out successfully.';

  @override
  String get loadingPleaseWait => 'Please wait...';

  @override
  String get loadingData => 'Loading data...';

  @override
  String get loadingImage => 'Loading image...';

  @override
  String get loadingAnalyzing => 'Analyzing food...';

  @override
  String get loadingProcessing => 'Processing...';

  @override
  String get emptyNoData => 'No data.';

  @override
  String get emptyNoMeals => 'No meals yet.';

  @override
  String get emptyNoHistory => 'No history yet.';

  @override
  String get emptyNoNotifications => 'No notifications.';

  @override
  String get dialogConfirmation => 'Confirmation';

  @override
  String get dialogError => 'Error';

  @override
  String get dialogSuccess => 'Success';

  @override
  String get dialogWarning => 'Warning';

  @override
  String get dialogInfo => 'Info';

  @override
  String get unitKg => 'kg';

  @override
  String get unitCm => 'cm';

  @override
  String get unitCal => 'kcal';

  @override
  String get unitGram => 'g';

  @override
  String get unitMl => 'ml';

  @override
  String get unitYears => 'years';

  @override
  String get navHome => 'Home';

  @override
  String get navScan => 'Scan';

  @override
  String get navHistory => 'Report';

  @override
  String get navPremium => 'Premium';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get profilePersonalInfo => 'Personal Info';

  @override
  String get profileHealthData => 'Health Data';

  @override
  String get profileGoals => 'Health Goals';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsTerms => 'Terms & Conditions';

  @override
  String get settingsHelp => 'Help';

  @override
  String get onboardingWelcome => 'Welcome to PlateMate';

  @override
  String get onboardingTitle1 => 'Scan Your Food';

  @override
  String get onboardingDesc1 =>
      'Take a photo of your food and get instant nutrition info';

  @override
  String get onboardingTitle2 => 'Track Daily Calories';

  @override
  String get onboardingDesc2 =>
      'Monitor your daily calorie and nutrition intake';

  @override
  String get onboardingTitle3 => 'Reach Your Health Goals';

  @override
  String get onboardingDesc3 =>
      'Get personalized recommendations to reach your goals';

  @override
  String get scanTitle => 'Scan Food';

  @override
  String get scanInstruction => 'Take a photo or pick from gallery';

  @override
  String get scanTakePhoto => 'Take Photo';

  @override
  String get scanFromGallery => 'Choose from Gallery';

  @override
  String get scanAnalyzing => 'Analyzing your food...';

  @override
  String get scanResult => 'Analysis Result';

  @override
  String get confirmDelete => 'Are you sure you want to delete?';

  @override
  String get confirmLogout => 'Are you sure you want to sign out?';

  @override
  String get confirmCancel => 'Are you sure you want to cancel?';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get emailHint => 'name@email.com';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get confirmPasswordHint => 'Confirm password';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Start your healthy journey';

  @override
  String get errorConfirmPasswordRequired =>
      'Confirm password cannot be empty.';

  @override
  String get onboardingStartNow => 'Get Started';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingNameTitle => 'What\'s your name?';

  @override
  String get onboardingNameHint => 'Enter your full name';

  @override
  String get onboardingGenderTitle => 'Your gender?';

  @override
  String get onboardingAgeTitle => 'How old are you?';

  @override
  String get onboardingAgeHint => 'Enter age';

  @override
  String onboardingAgeNote(int min, int max) {
    return 'Age must be between $min-$max years';
  }

  @override
  String get onboardingWeightTitle => 'What\'s your weight?';

  @override
  String get onboardingWeightHint => 'Enter weight';

  @override
  String onboardingWeightNote(int min, int max) {
    return 'Weight must be between $min-$max kg';
  }

  @override
  String get onboardingHeightTitle => 'What\'s your height?';

  @override
  String get onboardingHeightHint => 'Enter height';

  @override
  String onboardingHeightNote(int min, int max) {
    return 'Height must be between $min-$max cm';
  }

  @override
  String get onboardingActivityTitle => 'How active are you?';

  @override
  String get onboardingGoalTitle => 'What\'s your goal?';

  @override
  String get onboardingSummaryTitle => 'Calculation Result';

  @override
  String get onboardingSummaryProfileTitle => 'Profile';

  @override
  String onboardingSummaryName(Object name) {
    return 'Name: $name';
  }

  @override
  String onboardingSummaryGender(Object gender) {
    return 'Gender: $gender';
  }

  @override
  String onboardingSummaryAge(int age) {
    return 'Age: $age years';
  }

  @override
  String onboardingSummaryWeight(num weight) {
    return 'Weight: $weight kg';
  }

  @override
  String onboardingSummaryHeight(num height) {
    return 'Height: $height cm';
  }

  @override
  String get onboardingSummaryBmiTitle => 'Body Mass Index (BMI)';

  @override
  String onboardingSummaryBmiValue(num value) {
    return 'BMI: $value';
  }

  @override
  String onboardingSummaryBmiCategory(Object category) {
    return 'Category: $category';
  }

  @override
  String get onboardingSummaryMetabolismTitle => 'Metabolism';

  @override
  String onboardingSummaryBmr(num value) {
    return 'BMR: $value kcal/day';
  }

  @override
  String onboardingSummaryTdee(num value) {
    return 'TDEE: $value kcal/day';
  }

  @override
  String get onboardingSummaryGoalTitle => 'Daily Target';

  @override
  String onboardingSummaryGoal(Object goal) {
    return 'Goal: $goal';
  }

  @override
  String onboardingSummaryCalories(num value) {
    return 'Calorie Target: $value kcal/day';
  }

  @override
  String get onboardingSummaryPlaceholder =>
      'Complete the previous steps to see the results.';

  @override
  String get onboardingErrorUserNotFound =>
      'User not found. Please sign in again.';

  @override
  String get onboardingErrorIncompleteData =>
      'Incomplete data. Please finish all steps.';

  @override
  String get onboardingErrorSaveProfileFailed =>
      'Failed to save profile. Please try again.';

  @override
  String get activitySedentaryLabel => 'Sedentary';

  @override
  String get activityLightLabel => 'Lightly Active';

  @override
  String get activityModerateLabel => 'Moderately Active';

  @override
  String get activityActiveLabel => 'Active';

  @override
  String get activityVeryActiveLabel => 'Very Active';

  @override
  String get activitySedentaryDesc => 'Little or no exercise';

  @override
  String get activityLightDesc => 'Exercise 1-2 times per week';

  @override
  String get activityModerateDesc => 'Exercise 3-5 times per week';

  @override
  String get activityActiveDesc => 'Exercise 6-7 times per week';

  @override
  String get activityVeryActiveDesc => 'Intense exercise daily';

  @override
  String get goalLoseDesc => '500 calorie deficit per day';

  @override
  String get goalMaintainDesc => 'Maintain daily calories';

  @override
  String get goalGainDesc => '500 calorie surplus per day';

  @override
  String get addFoodTitle => 'Add Food';

  @override
  String get addFoodTabAi => 'AI';

  @override
  String get addFoodTabSearch => 'Search';

  @override
  String get addFoodTabManual => 'Manual';

  @override
  String get addFoodTabPhoto => 'Photo';

  @override
  String get addFoodAiInfo =>
      'Describe your food and AI will estimate its nutrition';

  @override
  String get addFoodAiHint => 'Example: Fried rice 1 plate, sweet iced tea';

  @override
  String get addFoodEstimateButton => 'Estimate';

  @override
  String get addFoodAiEmptyPrompt =>
      'Enter a food description for AI estimation';

  @override
  String get addFoodPhotoInfo =>
      'Take a photo of your food and AI will estimate its nutrition';

  @override
  String get addFoodSelectPhoto => 'Select Photo';

  @override
  String get addFoodTakePhoto => 'Take Photo';

  @override
  String get addFoodPhotoHint =>
      'Add a food description for better accuracy (optional)';

  @override
  String get addFoodPhotoEmptyPrompt => 'Take or select a food photo';

  @override
  String get addFoodAnalyzePhoto => 'Analyze Photo';

  @override
  String get noFoodDetected => 'No food detected. Please try a clearer photo.';

  @override
  String get photoAnalysisSuccess => 'Food analysis successful';

  @override
  String get premiumPhotoLockTitle => 'Photo Analysis is Premium';

  @override
  String get premiumPhotoLockMessage =>
      'Upgrade to Premium to unlock AI-powered food photo scanning';

  @override
  String get premiumPhotoLockUpgrade => 'Upgrade to Premium';

  @override
  String get premiumPhotoFeatureTitle => 'Unlock Photo Analysis';

  @override
  String get premiumPhotoFeatureDesc =>
      'AI photo scanning to identify and analyze food from images.';

  @override
  String get premiumPhotoUnlockAll =>
      'Unlock all premium features including photo analysis';

  @override
  String get addFoodSearchHint => 'Search food...';

  @override
  String get addFoodSelectMultiple => 'Select multiple';

  @override
  String addFoodSelectedCount(int count) {
    return '($count)';
  }

  @override
  String get manualFoodNameLabel => 'Food Name *';

  @override
  String get manualFoodNameHint => 'Example: Fried Rice';

  @override
  String get manualFoodNameRequired => 'Food name is required';

  @override
  String get manualCaloriesLabel => 'Calories (kcal) *';

  @override
  String get manualCaloriesRequired => 'Calories are required';

  @override
  String get manualCaloriesPositive => 'Calories must be a positive number';

  @override
  String get manualProteinLabel => 'Protein (g)';

  @override
  String get manualProteinPositive => 'Protein must be a positive number';

  @override
  String get manualCarbsLabel => 'Carbs (g)';

  @override
  String get manualCarbsPositive => 'Carbs must be a positive number';

  @override
  String get manualFatLabel => 'Fat (g)';

  @override
  String get manualFatPositive => 'Fat must be a positive number';

  @override
  String get manualAddToList => 'Add to list';

  @override
  String get manualAddToMealLabel => 'Add to *';

  @override
  String saveAllCount(int count) {
    return 'Save All ($count)';
  }

  @override
  String draftListTitle(int count) {
    return 'Food List ($count)';
  }

  @override
  String aiResultsTitle(int count) {
    return 'Estimated Results ($count)';
  }

  @override
  String addSelectedToMeal(int count) {
    return 'Add $count items to';
  }

  @override
  String get selectFoodFirst => 'Select food first';

  @override
  String addSelectedCount(int count) {
    return 'Add Selected ($count)';
  }

  @override
  String get addToMeal => 'Add to';

  @override
  String addAllCount(int count) {
    return 'Add All ($count)';
  }

  @override
  String get searchPrompt => 'Search food by name or category';

  @override
  String searchNoResults(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get aiDescriptionMin => 'Enter at least 5 characters';

  @override
  String get selectMealType => 'Please select a meal type';

  @override
  String get loginRequired => 'You must be logged in';

  @override
  String get noFoodsToAdd => 'No foods to add';

  @override
  String get addFoodLogSuccess => 'Added to food log';

  @override
  String get addFoodLogFailed => 'Failed to add to log';

  @override
  String errorWithDetails(Object error) {
    return 'An error occurred: $error';
  }

  @override
  String get draftInputPending => 'Press \"Add to list\" for the pending input';

  @override
  String get draftAdded => 'Added to list';

  @override
  String get servingSizeSingle => '1 serving';

  @override
  String get macroProteinShort => 'P';

  @override
  String get macroCarbsShort => 'C';

  @override
  String get macroFatShort => 'F';

  @override
  String get foodDetailServingLabel => 'Serving';

  @override
  String get foodDetailServingUnit => 'serving';

  @override
  String get foodDetailNutritionInfo => 'Nutrition Information';

  @override
  String get addToLog => 'Add to Log';

  @override
  String get homeErrorLoadingStats => 'Failed to load stats';

  @override
  String get homeErrorLoadingFoodLogs => 'Failed to load food logs';

  @override
  String get homeGenericUser => 'User';

  @override
  String get homeCalorieLabelOver => 'Over Calories';

  @override
  String get homeCalorieLabelRemaining => 'Calories Left';

  @override
  String get homeCalorieConsumed => 'Consumed';

  @override
  String get homeCalorieTarget => 'Target';

  @override
  String homeCalorieOverAmount(int amount) {
    return 'Over by $amount kcal';
  }

  @override
  String get labelCarbsShort => 'Carbs';

  @override
  String get homeWaterTitle => 'Water Intake';

  @override
  String homeWaterCount(int current, int target) {
    return '$current / $target glasses';
  }

  @override
  String get homeWaterDecreaseError => 'Failed to reduce water intake';

  @override
  String get homeWaterIncreaseError => 'Failed to add water intake';

  @override
  String get homeMealsToday => 'Today\'s Meals';

  @override
  String get homeNoMealsToday => 'No meals logged today';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferencesSection => 'Preferences';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsNotificationsSubtitle => 'Enable daily notifications';

  @override
  String get settingsWaterReminderTitle => 'Water reminder';

  @override
  String get settingsWaterReminderSubtitle => 'Remind daily water target';

  @override
  String get settingsHapticsTitle => 'Haptics';

  @override
  String get settingsHapticsSubtitle => 'Subtle feedback on key actions';

  @override
  String get settingsProfileTitle => 'Profile';

  @override
  String get settingsProfileSubtitle => 'Back to profile';

  @override
  String get settingsResetPasswordTitle => 'Reset password';

  @override
  String get settingsResetPasswordSubtitle => 'Send reset email';

  @override
  String get settingsSignOutSubtitle => 'Sign out of this account';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsResetPasswordDialogTitle => 'Reset Password';

  @override
  String get settingsResetPasswordSend => 'Send';

  @override
  String get settingsResetPasswordEmailSent =>
      'Reset email sent. Check your inbox.';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsPremiumActiveTitle => 'Premium active';

  @override
  String get settingsPremiumUpgradeTitle => 'Upgrade to Premium';

  @override
  String get settingsPremiumActiveSubtitle =>
      'Enjoy all premium features without limits';

  @override
  String get settingsPremiumUpgradeSubtitle =>
      'Unlock advanced features with no limits';

  @override
  String get settingsPremiumActiveInfo => 'Premium subscription active';

  @override
  String get settingsPremiumTrialCta => 'Start 14-day free trial';

  @override
  String get settingsPremiumBenefitAiTitle => 'Unlimited AI Estimation';

  @override
  String get settingsPremiumBenefitAiDesc =>
      'Scan food with AI as often as you want';

  @override
  String get settingsPremiumBenefitAnalyticsTitle => 'Advanced Analytics';

  @override
  String get settingsPremiumBenefitAnalyticsDesc =>
      'Detailed health insights with charts and stats';

  @override
  String get settingsPremiumBenefitMealPlanTitle => 'Custom Meal Plans';

  @override
  String get settingsPremiumBenefitMealPlanDesc =>
      'Create and tailor meal plans to your needs';

  @override
  String get settingsPremiumBenefitExportTitle => 'Export Data (PDF/CSV)';

  @override
  String get settingsPremiumBenefitExportDesc =>
      'Download your health data in PDF or CSV format';

  @override
  String get profileUpdateWeightTitle => 'Update Weight';

  @override
  String get profileUpdateHeightTitle => 'Update Height';

  @override
  String profileWeightRangeError(int min, int max) {
    return 'Weight must be between $min-$max kg';
  }

  @override
  String profileHeightRangeError(int min, int max) {
    return 'Height must be between $min-$max cm';
  }

  @override
  String get profileLoginAgain => 'Please sign in again';

  @override
  String get profileNotFound => 'Profile not found';

  @override
  String get profileSettingsTooltip => 'Settings';

  @override
  String get profileBmiTitle => 'Body Mass Index (BMI)';

  @override
  String get profileBodyDataTitle => 'Body Data';

  @override
  String get profileDailyTargetTitle => 'Daily Target';

  @override
  String get profileDailyCaloriesLabel => 'Daily Calorie Target';

  @override
  String get profileBmrLabel => 'BMR (Basal Metabolic Rate)';

  @override
  String get profileTdeeLabel => 'TDEE (Total Daily Energy Expenditure)';

  @override
  String get profileActivityGoalTitle => 'Activity & Goals';

  @override
  String get profileActivityLevelLabel => 'Activity Level';

  @override
  String get profileFitnessGoalLabel => 'Fitness Goal';

  @override
  String get profileActivityGoalHint =>
      'To change activity or goal, please contact admin or redo onboarding';

  @override
  String get errorTitleGeneral => 'Something went wrong';

  @override
  String get noConnectionTitle => 'No Connection';

  @override
  String get serverErrorTitle => 'Server Error';

  @override
  String get emptySearchTitle => 'Not found';

  @override
  String emptySearchSubtitle(Object query) {
    return 'No results for \"$query\".\\nTry another keyword.';
  }

  @override
  String get emptyNoConnectionTitle => 'No connection';

  @override
  String get emptyErrorTitle => 'Something went wrong';

  @override
  String get emptyNoMealsSubtitle =>
      'Start logging your meals today to track nutrition.';

  @override
  String get emptyHistorySubtitle => 'Your food history will appear here.';

  @override
  String get emptyAddMealAction => 'Add Food';

  @override
  String mealItemCount(int count) {
    return '- $count item';
  }

  @override
  String get validationEmailRequired => 'Email cannot be empty';

  @override
  String get validationPasswordRequired => 'Password cannot be empty';

  @override
  String get validationNameRequired => 'Name cannot be empty';

  @override
  String get validationValueRequired => 'Value cannot be empty';

  @override
  String get validationValueInvalidNumber => 'Value must be a number';

  @override
  String validationValueMin(num min) {
    return 'Minimum value is $min';
  }

  @override
  String validationValueMax(num max) {
    return 'Maximum value is $max';
  }

  @override
  String get validationAgeRequired => 'Age cannot be empty';

  @override
  String get validationAgeInvalid => 'Age must be a number';

  @override
  String validationAgeRange(int min, int max) {
    return 'Age must be between $min-$max years';
  }

  @override
  String get validationWeightRequired => 'Weight cannot be empty';

  @override
  String get validationWeightInvalid => 'Weight must be a number';

  @override
  String validationWeightRange(int min, int max) {
    return 'Weight must be between $min-$max kg';
  }

  @override
  String get validationHeightRequired => 'Height cannot be empty';

  @override
  String get validationHeightInvalid => 'Height must be a number';

  @override
  String validationHeightRange(int min, int max) {
    return 'Height must be between $min-$max cm';
  }

  @override
  String get bmiCategoryUnderweight => 'Underweight';

  @override
  String get bmiCategoryNormal => 'Normal';

  @override
  String get bmiCategoryOverweight => 'Overweight';

  @override
  String get bmiCategoryObese => 'Obese';

  @override
  String get bmiUnderweightDesc =>
      'Your weight is below ideal. Consider increasing your daily calorie intake.';

  @override
  String get bmiNormalDesc =>
      'Your weight is ideal. Keep a healthy diet and activity.';

  @override
  String get bmiOverweightDesc =>
      'Your weight is slightly above ideal. Consider reducing calories and increasing activity.';

  @override
  String get bmiObeseDesc =>
      'Your weight is high. Consider consulting a nutritionist or doctor.';

  @override
  String get offlineNoConnection => 'No internet connection';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get connectionWifi => 'WiFi';

  @override
  String get connectionMobile => 'Mobile';

  @override
  String get connectionEthernet => 'Ethernet';

  @override
  String get tooltipShowPassword => 'Show password';

  @override
  String get tooltipHidePassword => 'Hide password';

  @override
  String get btnGoHome => 'Go Home';

  @override
  String get errorPageNotFoundTitle => 'Page Not Found';

  @override
  String get errorPageNotFoundSubtitle =>
      'The page you are looking for does not exist.';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String get errorInvalidCredentials =>
      'Email or password is incorrect. Please try again.';

  @override
  String get errorEmailNotConfirmed =>
      'Email not confirmed. Please check your inbox.';

  @override
  String get errorEmailAlreadyRegistered =>
      'Email already registered. Use another email or sign in.';

  @override
  String get errorUserNotFound => 'User not found. Please check your email.';

  @override
  String get errorPasswordInvalid =>
      'Password is invalid. Minimum 6 characters.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Please wait a moment.';

  @override
  String get errorDataExists => 'Data already exists. Use different data.';

  @override
  String get errorRelatedDataNotFound =>
      'Related data not found. Please check again.';

  @override
  String get errorDataNotFound => 'Data not found.';

  @override
  String get errorPermissionDenied =>
      'You do not have permission for this action.';

  @override
  String get errorSaveFailed => 'Failed to save data. Please try again.';

  @override
  String get errorRequestCancelled => 'Request was canceled.';

  @override
  String get errorInsecureConnection =>
      'Connection is not secure. Check certificate.';

  @override
  String get errorInvalidApiKey =>
      'Invalid API key. Please check your Spoonacular API key.';

  @override
  String get errorApiQuotaExceeded =>
      'API quota exceeded. Please upgrade your Spoonacular plan.';

  @override
  String errorSearchFoodFailed(Object error) {
    return 'Failed to search food: $error';
  }

  @override
  String errorSearchUnexpected(Object error) {
    return 'Unexpected error while searching: $error';
  }

  @override
  String errorFoodDetailsFailed(Object error) {
    return 'Failed to get food details: $error';
  }

  @override
  String errorEstimateFoodFailed(Object error) {
    return 'Failed to estimate food: $error';
  }

  @override
  String get errorUserNotAuthenticated => 'User not authenticated.';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsTabSummary => 'Summary';

  @override
  String get analyticsTabTrends => 'Trends';

  @override
  String get analyticsTabInsights => 'Insights';

  @override
  String get range7Days => '7 days';

  @override
  String get range30Days => '30 days';

  @override
  String get range90Days => '90 days';

  @override
  String get analyticsCaloriesTitle => 'Calories Overview';

  @override
  String get analyticsAvgCalories => 'Average calories';

  @override
  String analyticsTargetCalories(Object value) {
    return 'Target: $value kcal';
  }

  @override
  String get analyticsMacroTitle => 'Macro Balance';

  @override
  String get analyticsWaterTitle => 'Hydration';

  @override
  String get analyticsAvgWater => 'Average water';

  @override
  String analyticsTargetWater(Object value) {
    return 'Target: $value glasses';
  }

  @override
  String get analyticsWeightTitle => 'Weight & BMI';

  @override
  String get analyticsNoWeightLogsSubtitle =>
      'Start logging your weight to see trends.';

  @override
  String get analyticsAddWeight => 'Add weight';

  @override
  String get analyticsLatestWeight => 'Latest weight';

  @override
  String get analyticsLatestBmi => 'Latest BMI';

  @override
  String get analyticsWeightChange => 'Change';

  @override
  String get analyticsWeightNoChange => 'No change';

  @override
  String get analyticsRecentWeights => 'Recent entries';

  @override
  String get trendCaloriesTitle => 'Calorie trend';

  @override
  String get trendMacroTitle => 'Macro trend';

  @override
  String get trendWeightTitle => 'Weight trend';

  @override
  String get trendBmiTitle => 'BMI trend';

  @override
  String get emptyNoInsights => 'No insights yet.';

  @override
  String get analyticsInsightsTitle => 'Insights';

  @override
  String get insightCaloriesOverTitle => 'Calories often high';

  @override
  String insightCaloriesOverDesc(Object value) {
    return 'Average intake $value kcal, above target.';
  }

  @override
  String get insightCaloriesUnderTitle => 'Calories often low';

  @override
  String insightCaloriesUnderDesc(Object value) {
    return 'Average intake $value kcal, below target.';
  }

  @override
  String get insightProteinLowTitle => 'Protein is low';

  @override
  String insightProteinLowDesc(Object value) {
    return 'Average protein $value g, below target.';
  }

  @override
  String get insightWaterLowTitle => 'Hydration is low';

  @override
  String insightWaterLowDesc(Object value) {
    return 'Average water $value glasses per day.';
  }

  @override
  String get insightWeightUpTitle => 'Weight trending up';

  @override
  String insightWeightUpDesc(Object value) {
    return 'Weight increased by $value kg.';
  }

  @override
  String get insightWeightDownTitle => 'Weight trending down';

  @override
  String insightWeightDownDesc(Object value) {
    return 'Weight decreased by $value kg.';
  }

  @override
  String get weightLogAddTitle => 'Add weight';

  @override
  String get weightLogEditTitle => 'Edit weight';

  @override
  String get weightLogInputLabel => 'Weight';

  @override
  String weightLogInvalidRange(int min, int max) {
    return 'Weight must be between $min-$max kg';
  }

  @override
  String get weightLogNotesLabel => 'Notes (optional)';

  @override
  String weightLogDateLabel(Object date) {
    return 'Date: $date';
  }

  @override
  String get weightLogPickDate => 'Pick date';

  @override
  String get unitGlass => 'glasses';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumHeroTitle => 'Unlock your nutrition edge';

  @override
  String get premiumHeroSubtitle =>
      'Advanced analytics, smarter AI, and meal planning.';

  @override
  String get premiumTrialBadge => '7-day free trial';

  @override
  String get premiumActiveLabel => 'Premium active';

  @override
  String get premiumSectionBenefits => 'What\'s included';

  @override
  String get premiumBenefitAnalyticsTitle => 'Analytics Pro';

  @override
  String get premiumBenefitAnalyticsDesc =>
      '30/90-day trends, deeper insights, and goals.';

  @override
  String get premiumBenefitAiTitle => 'AI Pro';

  @override
  String get premiumBenefitAiDesc =>
      'Multi-item estimation with smarter portions.';

  @override
  String get premiumBenefitPhotoTitle => 'Photo Estimation';

  @override
  String get premiumBenefitPhotoDesc => 'Estimate calories from a food photo.';

  @override
  String get premiumBenefitMealPlanTitle => 'Meal Planning';

  @override
  String get premiumBenefitMealPlanDesc =>
      'Weekly plans matched to your targets.';

  @override
  String get premiumBenefitReminderTitle => 'Smart Reminders';

  @override
  String get premiumBenefitReminderDesc =>
      'Flexible reminders for water, meals, and weigh-ins.';

  @override
  String get premiumBenefitProgressTitle => 'Progress Tools';

  @override
  String get premiumBenefitProgressDesc => 'Detailed BMI and weight trends.';

  @override
  String get premiumSectionPricing => 'Pricing';

  @override
  String get premiumPlanMonthly => 'Monthly';

  @override
  String get premiumPlanYearly => 'Yearly';

  @override
  String get premiumPriceMonthly => '\$1.5';

  @override
  String get premiumPriceYearly => '\$12.57';

  @override
  String get premiumPriceYearlyOriginal => '\$17.96';

  @override
  String get premiumYearlySavings => 'Save 30%';

  @override
  String get premiumCtaStart => 'Start Premium';

  @override
  String get premiumManage => 'Manage subscription';

  @override
  String get premiumCancelAnytime => 'Cancel anytime. No hidden fees.';

  @override
  String get premiumSectionFaq => 'FAQ';

  @override
  String get premiumFaqCancelTitle => 'Can I cancel anytime?';

  @override
  String get premiumFaqCancelDesc =>
      'Yes. You can cancel from your store account and keep access until the end of the period.';

  @override
  String get premiumFaqFreeTitle => 'Is the free plan still available?';

  @override
  String get premiumFaqFreeDesc =>
      'Yes. You can keep using core tracking features for free.';

  @override
  String get premiumFaqDiffTitle => 'What makes Premium different?';

  @override
  String get premiumFaqDiffDesc =>
      'Premium unlocks advanced analytics, AI features, and planning tools.';

  @override
  String get premiumNotAvailable => 'Premium checkout is not available yet.';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumPurchaseSuccess => 'Premium is active. Enjoy!';

  @override
  String get premiumRestoreSuccess => 'Purchases restored.';

  @override
  String get premiumPurchaseCancelled => 'Purchase cancelled.';
}
