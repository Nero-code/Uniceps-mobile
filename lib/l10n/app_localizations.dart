import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hi, '**
  String get hello;

  /// No description provided for @dietLogger.
  ///
  /// In en, this message translates to:
  /// **'Diet Logger'**
  String get dietLogger;

  /// No description provided for @dietLoggerDescription.
  ///
  /// In en, this message translates to:
  /// **'Log Daily meals, calories & macros'**
  String get dietLoggerDescription;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @signin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signin;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign In With Google'**
  String get signInWithGoogle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @emailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your E-mail Address'**
  String get emailError;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get passwordError;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get code;

  /// No description provided for @codeError.
  ///
  /// In en, this message translates to:
  /// **'Invalid Code!'**
  String get codeError;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @gymBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Please type in the code the Gym Gave you'**
  String get gymBoxTitle;

  /// No description provided for @authBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authBoxTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get profileTitle;

  /// No description provided for @setRepsError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number!'**
  String get setRepsError;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get checkYourEmail;

  /// No description provided for @signinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your workout routines and progress'**
  String get signinSubtitle;

  /// No description provided for @codeSentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to your inbox'**
  String get codeSentSubtitle;

  /// No description provided for @codeSentNoticePrefix.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to '**
  String get codeSentNoticePrefix;

  /// No description provided for @codeSentNoticeSuffix.
  ///
  /// In en, this message translates to:
  /// **'. Please check your inbox or spam folder.'**
  String get codeSentNoticeSuffix;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @workoutNotifications.
  ///
  /// In en, this message translates to:
  /// **'Workout Notifications'**
  String get workoutNotifications;

  /// No description provided for @measurementNotifications.
  ///
  /// In en, this message translates to:
  /// **'Measurement Notifications'**
  String get measurementNotifications;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'SKIP >'**
  String get skip;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @newVersion.
  ///
  /// In en, this message translates to:
  /// **'New Version Available'**
  String get newVersion;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level:'**
  String get level;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @nothingChanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing Changed'**
  String get nothingChanged;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutAlert.
  ///
  /// In en, this message translates to:
  /// **'Logout?'**
  String get logoutAlert;

  /// No description provided for @logoutAlertContents.
  ///
  /// In en, this message translates to:
  /// **'You are about to Logout of the app some of your data may be lost, Are you sure?'**
  String get logoutAlertContents;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @setCurrent.
  ///
  /// In en, this message translates to:
  /// **'Set Current'**
  String get setCurrent;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishAlertContent.
  ///
  /// In en, this message translates to:
  /// **'have you finished training? this session will be closed and marked as finished!'**
  String get finishAlertContent;

  /// No description provided for @practiceNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'An active session is waiting - practice now and stay on track'**
  String get practiceNotificationBody;

  /// No description provided for @welldone.
  ///
  /// In en, this message translates to:
  /// **'Well Done!'**
  String get welldone;

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get great;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @similarExercises.
  ///
  /// In en, this message translates to:
  /// **'Similar Exercises'**
  String get similarExercises;

  /// No description provided for @applyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to all'**
  String get applyToAll;

  /// No description provided for @dayLimitAlert.
  ///
  /// In en, this message translates to:
  /// **'Login to get 3 free days'**
  String get dayLimitAlert;

  /// No description provided for @routineLimitAlert.
  ///
  /// In en, this message translates to:
  /// **'Login to add routines'**
  String get routineLimitAlert;

  /// No description provided for @captainUniUpgradeQuote.
  ///
  /// In en, this message translates to:
  /// **'Are you ready to head to the top?\nThis is not just an upgrade... it\'s a map to your stronger and smarter version'**
  String get captainUniUpgradeQuote;

  /// No description provided for @importRoutine.
  ///
  /// In en, this message translates to:
  /// **'Import Routine'**
  String get importRoutine;

  /// No description provided for @importRoutineAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Make sure you have a file with .unx extension, then import it.'**
  String get importRoutineAlertContent;

  /// No description provided for @exportRoutine.
  ///
  /// In en, this message translates to:
  /// **'Export Routine'**
  String get exportRoutine;

  /// No description provided for @exportRoutineAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Do you want to export Routine'**
  String get exportRoutineAlertContent;

  /// No description provided for @exportRoutineAuthAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Please login to export this routine'**
  String get exportRoutineAuthAlertContent;

  /// No description provided for @exportRoutineDone.
  ///
  /// In en, this message translates to:
  /// **'Exported!, your file is ready'**
  String get exportRoutineDone;

  /// No description provided for @congrats.
  ///
  /// In en, this message translates to:
  /// **'Congratulations'**
  String get congrats;

  /// No description provided for @congratsContent.
  ///
  /// In en, this message translates to:
  /// **'Hurray!, Premium Plan activated, all app features are now unlocked, have fun!'**
  String get congratsContent;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @sessionsReport.
  ///
  /// In en, this message translates to:
  /// **'Sessions Report'**
  String get sessionsReport;

  /// No description provided for @weightsReport.
  ///
  /// In en, this message translates to:
  /// **'Weights Report'**
  String get weightsReport;

  /// No description provided for @exerciseDensity.
  ///
  /// In en, this message translates to:
  /// **'Exercise Density'**
  String get exerciseDensity;

  /// No description provided for @exerciseIntensity.
  ///
  /// In en, this message translates to:
  /// **'Exercise Intensity'**
  String get exerciseIntensity;

  /// No description provided for @exerciseVolume.
  ///
  /// In en, this message translates to:
  /// **'Exercise Volume'**
  String get exerciseVolume;

  /// No description provided for @physicalReport.
  ///
  /// In en, this message translates to:
  /// **'Physical Report'**
  String get physicalReport;

  /// No description provided for @progressRate.
  ///
  /// In en, this message translates to:
  /// **'Preogress Rate'**
  String get progressRate;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get owner;

  /// No description provided for @telephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get telephone;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptions;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @sport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get sport;

  /// No description provided for @measurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurements;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @calender.
  ///
  /// In en, this message translates to:
  /// **'Calender'**
  String get calender;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @attendenceLog.
  ///
  /// In en, this message translates to:
  /// **'Attendence Log'**
  String get attendenceLog;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add Exercise'**
  String get addExercise;

  /// No description provided for @addExerciseDescription.
  ///
  /// In en, this message translates to:
  /// **'Add description to exercise'**
  String get addExerciseDescription;

  /// No description provided for @addRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add Routine'**
  String get addRoutine;

  /// No description provided for @scrTitleMyRoutines.
  ///
  /// In en, this message translates to:
  /// **'My Routines'**
  String get scrTitleMyRoutines;

  /// No description provided for @scrTitleProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get scrTitleProfile;

  /// No description provided for @scrTitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get scrTitleSettings;

  /// No description provided for @scrTitlePerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get scrTitlePerformance;

  /// No description provided for @scrTitleCompareTool.
  ///
  /// In en, this message translates to:
  /// **'Compare Tool'**
  String get scrTitleCompareTool;

  /// No description provided for @setsAndRounds.
  ///
  /// In en, this message translates to:
  /// **'Sets & Rounds'**
  String get setsAndRounds;

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelected;

  /// No description provided for @unsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'Unsupported version of selected file'**
  String get unsupportedVersion;

  /// No description provided for @parserMismatch.
  ///
  /// In en, this message translates to:
  /// **'Unexpected file content'**
  String get parserMismatch;

  /// No description provided for @corruptedFile.
  ///
  /// In en, this message translates to:
  /// **'Cannot open, the file is Corrupted'**
  String get corruptedFile;

  /// No description provided for @startingImport.
  ///
  /// In en, this message translates to:
  /// **'Openning File...'**
  String get startingImport;

  /// No description provided for @gettingImagesImport.
  ///
  /// In en, this message translates to:
  /// **'Getting Images...'**
  String get gettingImagesImport;

  /// No description provided for @addingDaysImport.
  ///
  /// In en, this message translates to:
  /// **'Adding Days...'**
  String get addingDaysImport;

  /// No description provided for @addingItemsImport.
  ///
  /// In en, this message translates to:
  /// **'Adding Exercises...'**
  String get addingItemsImport;

  /// No description provided for @addingSetsImport.
  ///
  /// In en, this message translates to:
  /// **'Adding Sets...'**
  String get addingSetsImport;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Import Successful'**
  String get done;

  /// No description provided for @chooseLang.
  ///
  /// In en, this message translates to:
  /// **'Choose Language:'**
  String get chooseLang;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @gyms.
  ///
  /// In en, this message translates to:
  /// **'Gyms'**
  String get gyms;

  /// No description provided for @trainer.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get trainer;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @heightError.
  ///
  /// In en, this message translates to:
  /// **'Please put a valid Height'**
  String get heightError;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @weightError.
  ///
  /// In en, this message translates to:
  /// **'Please put a valid Weight'**
  String get weightError;

  /// No description provided for @lastWeight.
  ///
  /// In en, this message translates to:
  /// **'Last Weight'**
  String get lastWeight;

  /// No description provided for @arms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get arms;

  /// No description provided for @lArm.
  ///
  /// In en, this message translates to:
  /// **'Left Arm'**
  String get lArm;

  /// No description provided for @rArm.
  ///
  /// In en, this message translates to:
  /// **'Right Arm'**
  String get rArm;

  /// No description provided for @humerus.
  ///
  /// In en, this message translates to:
  /// **'Humerus'**
  String get humerus;

  /// No description provided for @lHumerus.
  ///
  /// In en, this message translates to:
  /// **'Left Humerus'**
  String get lHumerus;

  /// No description provided for @rHumerus.
  ///
  /// In en, this message translates to:
  /// **'Right Humerus'**
  String get rHumerus;

  /// No description provided for @legs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get legs;

  /// No description provided for @lLeg.
  ///
  /// In en, this message translates to:
  /// **'Left Leg'**
  String get lLeg;

  /// No description provided for @rLeg.
  ///
  /// In en, this message translates to:
  /// **'Right Leg'**
  String get rLeg;

  /// No description provided for @thighs.
  ///
  /// In en, this message translates to:
  /// **'Thighs'**
  String get thighs;

  /// No description provided for @lThigh.
  ///
  /// In en, this message translates to:
  /// **'Left Thigh'**
  String get lThigh;

  /// No description provided for @rThigh.
  ///
  /// In en, this message translates to:
  /// **'Right Thigh'**
  String get rThigh;

  /// No description provided for @nick.
  ///
  /// In en, this message translates to:
  /// **'Nick'**
  String get nick;

  /// No description provided for @shoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get shoulders;

  /// No description provided for @waist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get waist;

  /// No description provided for @chest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get chest;

  /// No description provided for @hips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get hips;

  /// No description provided for @checkDate.
  ///
  /// In en, this message translates to:
  /// **'Check Date'**
  String get checkDate;

  /// No description provided for @enteredAt.
  ///
  /// In en, this message translates to:
  /// **'Entered At'**
  String get enteredAt;

  /// No description provided for @exitedAt.
  ///
  /// In en, this message translates to:
  /// **'Exited At'**
  String get exitedAt;

  /// No description provided for @codeNum.
  ///
  /// In en, this message translates to:
  /// **'Code Number'**
  String get codeNum;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No Records to show'**
  String get empty;

  /// No description provided for @emptySubs.
  ///
  /// In en, this message translates to:
  /// **'No Subscriptions'**
  String get emptySubs;

  /// No description provided for @emptyMeasure.
  ///
  /// In en, this message translates to:
  /// **'No Measurements to compare, insert you body measurements to see the results'**
  String get emptyMeasure;

  /// No description provided for @emptyExcercises.
  ///
  /// In en, this message translates to:
  /// **'No Exercises'**
  String get emptyExcercises;

  /// No description provided for @emptySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No Subscriptions yet'**
  String get emptySubscriptions;

  /// No description provided for @emptyMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No Measurements yet'**
  String get emptyMeasurements;

  /// No description provided for @emptyExercisesList.
  ///
  /// In en, this message translates to:
  /// **'No Exercises in this Group'**
  String get emptyExercisesList;

  /// No description provided for @emptyGymsList.
  ///
  /// In en, this message translates to:
  /// **'No Gyms Available'**
  String get emptyGymsList;

  /// No description provided for @emptyHandshakes.
  ///
  /// In en, this message translates to:
  /// **'you are not a member of any gym'**
  String get emptyHandshakes;

  /// No description provided for @emptyTriningDaysMap.
  ///
  /// In en, this message translates to:
  /// **'No Training Program yet'**
  String get emptyTriningDaysMap;

  /// No description provided for @emptyHomeCard.
  ///
  /// In en, this message translates to:
  /// **'No Gym Specified, select a gym to load data'**
  String get emptyHomeCard;

  /// No description provided for @emptyAttendence.
  ///
  /// In en, this message translates to:
  /// **'Not a member'**
  String get emptyAttendence;

  /// No description provided for @emptyRoutineItems.
  ///
  /// In en, this message translates to:
  /// **'No items, try the (+) button'**
  String get emptyRoutineItems;

  /// No description provided for @emptyDays.
  ///
  /// In en, this message translates to:
  /// **'No days, press + to add a day!'**
  String get emptyDays;

  /// No description provided for @emptyRoutines.
  ///
  /// In en, this message translates to:
  /// **'Lets build a special workout to achieve your goals!'**
  String get emptyRoutines;

  /// No description provided for @noValues.
  ///
  /// In en, this message translates to:
  /// **'No Values'**
  String get noValues;

  /// No description provided for @invalidValues.
  ///
  /// In en, this message translates to:
  /// **'Invalid Values'**
  String get invalidValues;

  /// No description provided for @noValuesPositiveStatement.
  ///
  /// In en, this message translates to:
  /// **'Do a workout to reveal your stats'**
  String get noValuesPositiveStatement;

  /// No description provided for @sessionsReportNoValues.
  ///
  /// In en, this message translates to:
  /// **'No sessions found for this routine, Try practicing!'**
  String get sessionsReportNoValues;

  /// No description provided for @sessionsReportInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Malformed sessions values!'**
  String get sessionsReportInvalidValues;

  /// No description provided for @logsReportNoValues.
  ///
  /// In en, this message translates to:
  /// **'No Logs found for this routine'**
  String get logsReportNoValues;

  /// No description provided for @logsReportInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Malformed logs!'**
  String get logsReportInvalidValues;

  /// No description provided for @physicalReportNoValues.
  ///
  /// In en, this message translates to:
  /// **'No measurements found, Try measuring yourself!'**
  String get physicalReportNoValues;

  /// No description provided for @physicalReportInvalidValues.
  ///
  /// In en, this message translates to:
  /// **'Malformed Measurements!'**
  String get physicalReportInvalidValues;

  /// No description provided for @physicalReportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Note: these values are not completely accurate, medical information should come from professionals'**
  String get physicalReportDisclaimer;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'something went wrong'**
  String get error;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @pName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pName;

  /// No description provided for @pNameError.
  ///
  /// In en, this message translates to:
  /// **'Please Enter your Full name'**
  String get pNameError;

  /// No description provided for @phoneNum.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNum;

  /// No description provided for @phoneNumError.
  ///
  /// In en, this message translates to:
  /// **'Please Enter your Phone Number'**
  String get phoneNumError;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth:'**
  String get birthDate;

  /// No description provided for @birthDateError.
  ///
  /// In en, this message translates to:
  /// **'Please Enter your Year of Birth'**
  String get birthDateError;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderError.
  ///
  /// In en, this message translates to:
  /// **'Please choose your Gender'**
  String get genderError;

  /// No description provided for @pNameDescription.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Uniceps! Let\'s get to know you. What should we call you? Your name will be used to personalize your experience.'**
  String get pNameDescription;

  /// No description provided for @pGenderDescription.
  ///
  /// In en, this message translates to:
  /// **'Knowing your gender helps us provide more accurate physiological reports, such as BMR and Body Fat calculations.'**
  String get pGenderDescription;

  /// No description provided for @pBirthDateDescription.
  ///
  /// In en, this message translates to:
  /// **'Your age is a key factor in many fitness calculations. Please provide your date of birth so we can calculate your stats accurately.'**
  String get pBirthDateDescription;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhoto;

  /// No description provided for @removePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhotoTitle;

  /// No description provided for @removePhotoContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your profile photo?'**
  String get removePhotoContent;

  /// No description provided for @pPhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'A profile picture makes your account feel like home. You can upload one now or skip this step if you prefer.'**
  String get pPhotoDescription;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @pGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get pGoal;

  /// No description provided for @pGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'What is your primary fitness goal? This helps us tailor your experience.'**
  String get pGoalDescription;

  /// No description provided for @bulking.
  ///
  /// In en, this message translates to:
  /// **'Bulking'**
  String get bulking;

  /// No description provided for @losingWeight.
  ///
  /// In en, this message translates to:
  /// **'Losing Weight'**
  String get losingWeight;

  /// No description provided for @maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenance;

  /// No description provided for @pActivityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get pActivityLevel;

  /// No description provided for @pActivityLevelDescription.
  ///
  /// In en, this message translates to:
  /// **'How active is your daily life (outside of the gym)?'**
  String get pActivityLevelDescription;

  /// No description provided for @sedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get sedentary;

  /// No description provided for @lightlyActive.
  ///
  /// In en, this message translates to:
  /// **'Lightly Active'**
  String get lightlyActive;

  /// No description provided for @moderatelyActive.
  ///
  /// In en, this message translates to:
  /// **'Moderately Active'**
  String get moderatelyActive;

  /// No description provided for @veryActive.
  ///
  /// In en, this message translates to:
  /// **'Very Active'**
  String get veryActive;

  /// No description provided for @extraActive.
  ///
  /// In en, this message translates to:
  /// **'Extra Active'**
  String get extraActive;

  /// No description provided for @pGoalError.
  ///
  /// In en, this message translates to:
  /// **'Please select your goal'**
  String get pGoalError;

  /// No description provided for @pActivityLevelError.
  ///
  /// In en, this message translates to:
  /// **'Please select your activity level'**
  String get pActivityLevelError;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @both.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get both;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @notPaid.
  ///
  /// In en, this message translates to:
  /// **'Not Paid'**
  String get notPaid;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remainder'**
  String get remaining;

  /// No description provided for @versionInfo.
  ///
  /// In en, this message translates to:
  /// **'Version Info'**
  String get versionInfo;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @versionDate.
  ///
  /// In en, this message translates to:
  /// **'Release Date'**
  String get versionDate;

  /// No description provided for @developers.
  ///
  /// In en, this message translates to:
  /// **'Developers'**
  String get developers;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportPage.
  ///
  /// In en, this message translates to:
  /// **'Our Page'**
  String get supportPage;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @userAgreement.
  ///
  /// In en, this message translates to:
  /// **'User Agreement'**
  String get userAgreement;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @noGymSpecified.
  ///
  /// In en, this message translates to:
  /// **'you\'re not a member of any gym'**
  String get noGymSpecified;

  /// No description provided for @noTrainingProgram.
  ///
  /// In en, this message translates to:
  /// **'you don\'t have a training program'**
  String get noTrainingProgram;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet Available'**
  String get errNoInternet;

  /// No description provided for @errServerException.
  ///
  /// In en, this message translates to:
  /// **'An error occurred from our side, try again later'**
  String get errServerException;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get errUnknown;

  /// No description provided for @errOpenSessionDelete.
  ///
  /// In en, this message translates to:
  /// **'you can\'t delete with an open session!'**
  String get errOpenSessionDelete;

  /// No description provided for @errExportRoutine.
  ///
  /// In en, this message translates to:
  /// **'Failed!, Could not export routine'**
  String get errExportRoutine;

  /// No description provided for @endOfSubDate.
  ///
  /// In en, this message translates to:
  /// **'End of subscription Date'**
  String get endOfSubDate;

  /// No description provided for @dayQuete.
  ///
  /// In en, this message translates to:
  /// **'what\'re you going to train today?'**
  String get dayQuete;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Start...'**
  String get letsStart;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Daily Routine'**
  String get map;

  /// No description provided for @availableGyms.
  ///
  /// In en, this message translates to:
  /// **'Available Gyms'**
  String get availableGyms;

  /// No description provided for @deleteBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteBtn;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccount;

  /// No description provided for @deleteAccountContent.
  ///
  /// In en, this message translates to:
  /// **'you are about to delete your account within Uniceps System, Are you sure?'**
  String get deleteAccountContent;

  /// No description provided for @chackForUpdate.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get chackForUpdate;

  /// No description provided for @gettingRoutine.
  ///
  /// In en, this message translates to:
  /// **'Getting Routine...'**
  String get gettingRoutine;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// No description provided for @guestModeEditErr.
  ///
  /// In en, this message translates to:
  /// **'Guest mode not allowed to edit'**
  String get guestModeEditErr;

  /// No description provided for @newRoutine.
  ///
  /// In en, this message translates to:
  /// **'New Routine'**
  String get newRoutine;

  /// No description provided for @sortDays.
  ///
  /// In en, this message translates to:
  /// **'Sort Days'**
  String get sortDays;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get hour;

  /// No description provided for @captainUni.
  ///
  /// In en, this message translates to:
  /// **'Captain Uni'**
  String get captainUni;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @paymentDone.
  ///
  /// In en, this message translates to:
  /// **'Plan Bought Successfuly'**
  String get paymentDone;

  /// No description provided for @paymentDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Choose your preffered payment method'**
  String get paymentDialogContent;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @buyPlanQuestion.
  ///
  /// In en, this message translates to:
  /// **'Buy Plan?'**
  String get buyPlanQuestion;

  /// No description provided for @buyPlancontent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to buy {planName}! the durations will accumilate if previous plan is present'**
  String buyPlancontent(Object planName);

  /// No description provided for @memberDurationAlart.
  ///
  /// In en, this message translates to:
  /// **'you still have {count}! day(s) till {date}!'**
  String memberDurationAlart(Object count, Object date);

  /// No description provided for @muscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle Group: {group}'**
  String muscleGroup(Object group);

  /// No description provided for @deleteAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {item}? all related items will also be deleted.'**
  String deleteAlertContent(Object item);

  /// No description provided for @setCurrentAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Set {item} as your current Routine?'**
  String setCurrentAlertContent(Object item);

  /// No description provided for @activationReminder.
  ///
  /// In en, this message translates to:
  /// **'Your Subscription will end after {days} day(s)'**
  String activationReminder(Object days);

  /// No description provided for @signInAlert.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see all features'**
  String get signInAlert;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @activateAlert.
  ///
  /// In en, this message translates to:
  /// **'Activate your account to unlock your FULL potential'**
  String get activateAlert;

  /// No description provided for @activationAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Activate to unlock ALL content'**
  String get activationAlertContent;

  /// No description provided for @captainUniAboutContent.
  ///
  /// In en, this message translates to:
  /// **'Hello, I’m Captain Uni.\nI’m the virtual guide who will accompany you inside the Uniceps app, and my job is to make every step easy and your experience smooth and clear.\nMy main role is to introduce you to the app and show you how to use each section without any confusion.\nI also help you choose the workout program that fits you best, so you can start your journey the right way.\nWith every workout you complete, I collect your stats and show you your results, so you can see your progress day by day.\nI can’t promise to change your life overnight… but I can promise to stay by your side at every stage.\nI’m here to guide you, explain things, and encourage you, so you can get the most out of the app.\nAnd in the end… consider me a friend and an experienced companion walking with you step by step, happy to see you improving.'**
  String get captainUniAboutContent;

  /// No description provided for @msgSlowConnection.
  ///
  /// In en, this message translates to:
  /// **'Weak internet connection'**
  String get msgSlowConnection;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @changeExercisesLang.
  ///
  /// In en, this message translates to:
  /// **'Change Exercises Language'**
  String get changeExercisesLang;

  /// No description provided for @selectFilter.
  ///
  /// In en, this message translates to:
  /// **'Select Filter'**
  String get selectFilter;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @muscleHead.
  ///
  /// In en, this message translates to:
  /// **'Muscle Head'**
  String get muscleHead;

  /// No description provided for @laterals.
  ///
  /// In en, this message translates to:
  /// **'Laterals'**
  String get laterals;

  /// No description provided for @secondaryMuscles.
  ///
  /// In en, this message translates to:
  /// **'Secondary Muscles'**
  String get secondaryMuscles;

  /// No description provided for @muscleGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Muscle Group'**
  String get muscleGroupLabel;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @muscles.
  ///
  /// In en, this message translates to:
  /// **'Muscles'**
  String get muscles;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @totalAccumulation.
  ///
  /// In en, this message translates to:
  /// **'Total Accumulation'**
  String get totalAccumulation;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak'**
  String get longestStreak;

  /// No description provided for @totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Total Sessions'**
  String get totalSessions;

  /// No description provided for @totalWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Weight'**
  String get totalWeightLabel;

  /// No description provided for @totalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total Duration'**
  String get totalDuration;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// No description provided for @efficiencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get efficiencyLabel;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'Kg'**
  String get kg;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get min;

  /// No description provided for @kgPerMin.
  ///
  /// In en, this message translates to:
  /// **'Kg/min'**
  String get kgPerMin;

  /// No description provided for @downloadingExercises.
  ///
  /// In en, this message translates to:
  /// **'Downloading Exercises'**
  String get downloadingExercises;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileName;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @fileType.
  ///
  /// In en, this message translates to:
  /// **'File Type'**
  String get fileType;

  /// No description provided for @schemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Schema Version'**
  String get schemaVersion;

  /// No description provided for @errUnsupportedFileType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type'**
  String get errUnsupportedFileType;

  /// No description provided for @errFileParse.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse file'**
  String get errFileParse;

  /// No description provided for @dietPlans.
  ///
  /// In en, this message translates to:
  /// **'Diet Plans'**
  String get dietPlans;

  /// No description provided for @addPlan.
  ///
  /// In en, this message translates to:
  /// **'Add Plan'**
  String get addPlan;

  /// No description provided for @renamePlan.
  ///
  /// In en, this message translates to:
  /// **'Rename Plan'**
  String get renamePlan;

  /// No description provided for @deletePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete Plan'**
  String get deletePlan;

  /// No description provided for @myDietPlans.
  ///
  /// In en, this message translates to:
  /// **'My Diet Plans'**
  String get myDietPlans;

  /// No description provided for @createFirstPlan.
  ///
  /// In en, this message translates to:
  /// **'Create First Plan'**
  String get createFirstPlan;

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get createdOn;

  /// No description provided for @noDaysInPlan.
  ///
  /// In en, this message translates to:
  /// **'No days in this plan'**
  String get noDaysInPlan;

  /// No description provided for @addMeal.
  ///
  /// In en, this message translates to:
  /// **'Add Meal'**
  String get addMeal;

  /// No description provided for @deleteMeal.
  ///
  /// In en, this message translates to:
  /// **'Delete Meal'**
  String get deleteMeal;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get addIngredient;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @enterAmountGrams.
  ///
  /// In en, this message translates to:
  /// **'Enter amount (grams)'**
  String get enterAmountGrams;

  /// No description provided for @caloriesPer100g.
  ///
  /// In en, this message translates to:
  /// **'per 100g'**
  String get caloriesPer100g;

  /// No description provided for @todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get todaySummary;

  /// No description provided for @caloriesGoal.
  ///
  /// In en, this message translates to:
  /// **'Calories Goal'**
  String get caloriesGoal;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get left;

  /// No description provided for @over.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get over;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @fats.
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get fats;

  /// No description provided for @kcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get kcal;

  /// No description provided for @grams.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get grams;

  /// No description provided for @noLogsToday.
  ///
  /// In en, this message translates to:
  /// **'No records, Log what you ate today'**
  String get noLogsToday;

  /// No description provided for @addDietLog.
  ///
  /// In en, this message translates to:
  /// **'Add Diet Log'**
  String get addDietLog;

  /// No description provided for @searchFood.
  ///
  /// In en, this message translates to:
  /// **'Search for food...'**
  String get searchFood;

  /// No description provided for @addCustomEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Entry'**
  String get addCustomEntry;

  /// No description provided for @manuallyEnterMacros.
  ///
  /// In en, this message translates to:
  /// **'Manually enter calories and macros'**
  String get manuallyEnterMacros;

  /// No description provided for @typeToFindIngredients.
  ///
  /// In en, this message translates to:
  /// **'Type to find ingredients'**
  String get typeToFindIngredients;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @amountGrams.
  ///
  /// In en, this message translates to:
  /// **'Amount (grams)'**
  String get amountGrams;

  /// No description provided for @addToDailyLog.
  ///
  /// In en, this message translates to:
  /// **'Add to Daily Log'**
  String get addToDailyLog;

  /// No description provided for @customEntry.
  ///
  /// In en, this message translates to:
  /// **'Custom Entry'**
  String get customEntry;

  /// No description provided for @entryName.
  ///
  /// In en, this message translates to:
  /// **'Entry Name'**
  String get entryName;

  /// No description provided for @macros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get macros;

  /// No description provided for @saveCustomLog.
  ///
  /// In en, this message translates to:
  /// **'Save Custom Log'**
  String get saveCustomLog;

  /// No description provided for @estimatedNutrition.
  ///
  /// In en, this message translates to:
  /// **'Estimated Nutrition'**
  String get estimatedNutrition;

  /// No description provided for @deleteIngredient.
  ///
  /// In en, this message translates to:
  /// **'Delete Ingredient?'**
  String get deleteIngredient;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String deleteConfirm(Object name);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @servingSize.
  ///
  /// In en, this message translates to:
  /// **'Serving Size'**
  String get servingSize;

  /// No description provided for @macrosPerServing.
  ///
  /// In en, this message translates to:
  /// **'Macros per serving'**
  String get macrosPerServing;

  /// No description provided for @userGeneratedContent.
  ///
  /// In en, this message translates to:
  /// **'User Generated Content'**
  String get userGeneratedContent;

  /// No description provided for @nutritionPerServing.
  ///
  /// In en, this message translates to:
  /// **'Nutrition (per serving)'**
  String get nutritionPerServing;

  /// No description provided for @ingredientsDbInfo.
  ///
  /// In en, this message translates to:
  /// **'This is the ingredients database, you can only edit what you personally added'**
  String get ingredientsDbInfo;

  /// No description provided for @meat.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get meat;

  /// No description provided for @dairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get dairy;

  /// No description provided for @grains.
  ///
  /// In en, this message translates to:
  /// **'Grains'**
  String get grains;

  /// No description provided for @fruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruits;

  /// No description provided for @vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get vegetables;

  /// No description provided for @noActiveRoutine.
  ///
  /// In en, this message translates to:
  /// **'No Active Routine'**
  String get noActiveRoutine;

  /// No description provided for @setupRoutineSub.
  ///
  /// In en, this message translates to:
  /// **'Select or build a custom program to start training'**
  String get setupRoutineSub;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set Up'**
  String get setUp;

  /// No description provided for @currentProgram.
  ///
  /// In en, this message translates to:
  /// **'CURRENT PROGRAM'**
  String get currentProgram;

  /// No description provided for @suggestedNext.
  ///
  /// In en, this message translates to:
  /// **'Suggested Next'**
  String get suggestedNext;

  /// No description provided for @startDay.
  ///
  /// In en, this message translates to:
  /// **'Start {dayName}'**
  String startDay(Object dayName);

  /// No description provided for @activeSessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE SESSION IN PROGRESS'**
  String get activeSessionInProgress;

  /// No description provided for @explorePremadeRoutines.
  ///
  /// In en, this message translates to:
  /// **'Explore Premade Routines'**
  String get explorePremadeRoutines;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @trainingDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Training Days'**
  String trainingDaysCount(Object count);

  /// No description provided for @errLoadPremadeRoutines.
  ///
  /// In en, this message translates to:
  /// **'Failed to load premade routines'**
  String get errLoadPremadeRoutines;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @routineDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Routine downloaded successfully'**
  String get routineDownloaded;

  /// No description provided for @routineDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download routine'**
  String get routineDownloadFailed;

  /// No description provided for @changeIngredientsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Ingredients Language'**
  String get changeIngredientsLanguage;

  /// No description provided for @changingIngredientsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Changing library language...'**
  String get changingIngredientsLanguage;

  /// No description provided for @langChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully'**
  String get langChangedSuccess;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get deleteSuccess;

  /// No description provided for @downloadingRoutine.
  ///
  /// In en, this message translates to:
  /// **'Downloading Routine...'**
  String get downloadingRoutine;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelNovice.
  ///
  /// In en, this message translates to:
  /// **'Novice'**
  String get levelNovice;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @levelElite.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get levelElite;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required!'**
  String get fieldRequired;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noTrainingHistory.
  ///
  /// In en, this message translates to:
  /// **'No training history recorded yet.'**
  String get noTrainingHistory;

  /// No description provided for @pr.
  ///
  /// In en, this message translates to:
  /// **'PR'**
  String get pr;

  /// No description provided for @bestWeight.
  ///
  /// In en, this message translates to:
  /// **'Best Weight'**
  String get bestWeight;

  /// No description provided for @estOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM'**
  String get estOneRepMax;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @cancelSessionAlertContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel? This session will be deleted and all progress will be lost.'**
  String get cancelSessionAlertContent;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @maxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxLabel;

  /// No description provided for @volLabel.
  ///
  /// In en, this message translates to:
  /// **'Vol'**
  String get volLabel;

  /// No description provided for @errLoadSessions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load sessions'**
  String get errLoadSessions;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @avgProgress.
  ///
  /// In en, this message translates to:
  /// **'Avg Progress'**
  String get avgProgress;

  /// No description provided for @totalVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Volume'**
  String get totalVolumeLabel;

  /// No description provided for @timeSpent.
  ///
  /// In en, this message translates to:
  /// **'Time Spent'**
  String get timeSpent;

  /// No description provided for @fromAnyDate.
  ///
  /// In en, this message translates to:
  /// **'From: Any Date'**
  String get fromAnyDate;

  /// No description provided for @toToday.
  ///
  /// In en, this message translates to:
  /// **'To: Today'**
  String get toToday;

  /// No description provided for @clearDateFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Date Filter'**
  String get clearDateFilter;

  /// No description provided for @noSessionsInRange.
  ///
  /// In en, this message translates to:
  /// **'No finished sessions found in selected range'**
  String get noSessionsInRange;

  /// No description provided for @analysisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Analysis Period'**
  String get analysisPeriod;

  /// No description provided for @days7.
  ///
  /// In en, this message translates to:
  /// **'7 Days'**
  String get days7;

  /// No description provided for @days30.
  ///
  /// In en, this message translates to:
  /// **'30 Days'**
  String get days30;

  /// No description provided for @months3.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get months3;

  /// No description provided for @year1.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get year1;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @muscleEvolutionTrend.
  ///
  /// In en, this message translates to:
  /// **'Muscle Evolution Trend'**
  String get muscleEvolutionTrend;

  /// No description provided for @growth.
  ///
  /// In en, this message translates to:
  /// **'growth'**
  String get growth;

  /// No description provided for @errLoadSummary.
  ///
  /// In en, this message translates to:
  /// **'Failed to load summary'**
  String get errLoadSummary;

  /// No description provided for @consistencyHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Consistency Heatmap'**
  String get consistencyHeatmap;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} Day Streak'**
  String dayStreak(Object count);

  /// No description provided for @longestStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {count} days'**
  String longestStreakLabel(Object count);

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @sessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionLabel;

  /// No description provided for @progressiveOverloadTrend.
  ///
  /// In en, this message translates to:
  /// **'Progressive Overload Trend'**
  String get progressiveOverloadTrend;

  /// No description provided for @weeklyVolumeProgression.
  ///
  /// In en, this message translates to:
  /// **'Weekly Volume Progression (in k kg)'**
  String get weeklyVolumeProgression;

  /// No description provided for @volumeIncreasedTip.
  ///
  /// In en, this message translates to:
  /// **'Volume has increased compared to last week. Great job maintaining progressive overload!'**
  String get volumeIncreasedTip;

  /// No description provided for @volumeDecreasedTip.
  ///
  /// In en, this message translates to:
  /// **'Volume decreased this week. Focus on recovery and steady progressive overload.'**
  String get volumeDecreasedTip;

  /// No description provided for @noMuscleFocusData.
  ///
  /// In en, this message translates to:
  /// **'No muscle focus data available for this period'**
  String get noMuscleFocusData;

  /// No description provided for @muscleFocusBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Muscle Focus Breakdown'**
  String get muscleFocusBreakdown;

  /// No description provided for @underweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get underweight;

  /// No description provided for @normalWeight.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normalWeight;

  /// No description provided for @overweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get overweight;

  /// No description provided for @obese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get obese;

  /// No description provided for @bodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body Fat'**
  String get bodyFat;

  /// No description provided for @metabolism.
  ///
  /// In en, this message translates to:
  /// **'Metabolism'**
  String get metabolism;

  /// No description provided for @workoutReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout starting soon'**
  String get workoutReminderTitle;

  /// No description provided for @workoutReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your usual workout starts in 60 minutes.'**
  String get workoutReminderBody;

  /// No description provided for @measurementReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly body measurements'**
  String get measurementReminderTitle;

  /// No description provided for @measurementReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Month-end is approaching—log your body measurements.'**
  String get measurementReminderBody;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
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
