import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  ///
  ///
  /// In en, this message translates to:
  /// **'Radius: {arg1} m'**
  String radiusM(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sign Out?'**
  String get signOut;

  ///
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get sureWantSignOut;

  ///
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutButton;

  ///
  ///
  /// In en, this message translates to:
  /// **'Hello, {arg1}'**
  String hello(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Caring for {arg1}'**
  String caringFor(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  ///
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  ///
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  ///
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  ///
  ///
  /// In en, this message translates to:
  /// **'Delete Safe Zone?'**
  String get deleteSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  ///
  ///
  /// In en, this message translates to:
  /// **'No safe zones set yet.\\nTap \"Add Safe Zone\" to set one, like \"Home\".'**
  String get noSafeZonesSetYetNtap;

  ///
  ///
  /// In en, this message translates to:
  /// **'Radius: {arg1} m'**
  String radiusMetersLabel(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  ///
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  ///
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  ///
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  ///
  ///
  /// In en, this message translates to:
  /// **'Repeat Daily'**
  String get repeatDaily;

  ///
  ///
  /// In en, this message translates to:
  /// **'Task repeats every day at this time'**
  String get taskRepeatsEveryDayTime;

  ///
  ///
  /// In en, this message translates to:
  /// **'Send Notification'**
  String get sendNotification;

  ///
  ///
  /// In en, this message translates to:
  /// **'Patient gets a reminder alert'**
  String get patientGetsReminderAlert;

  ///
  ///
  /// In en, this message translates to:
  /// **'No memories added yet.'**
  String get noMemoriesAddedYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1} · {arg2}'**
  String text(String arg1, String arg2, String arg3);

  ///
  ///
  /// In en, this message translates to:
  /// **'Snooze 5 min'**
  String get snoozeMin;

  ///
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  ///
  ///
  /// In en, this message translates to:
  /// **'Choose something to help you feel relaxed.'**
  String get chooseSomethingHelpFeelRelaxed;

  ///
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  ///
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  ///
  ///
  /// In en, this message translates to:
  /// **'Checking photo…'**
  String get checkingPhoto;

  ///
  ///
  /// In en, this message translates to:
  /// **'Tap to add a photo'**
  String get tapAddPhoto;

  ///
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  ///
  ///
  /// In en, this message translates to:
  /// **'Relation / Category'**
  String get relationCategory;

  ///
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  ///
  ///
  /// In en, this message translates to:
  /// **'Voice Description'**
  String get voiceDescription;

  ///
  ///
  /// In en, this message translates to:
  /// **'Record your voice describing this photo — the patient will hear it.'**
  String get recordVoiceDescribingPhotoPatientHear;

  ///
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  ///
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  ///
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get uploadFile;

  ///
  ///
  /// In en, this message translates to:
  /// **'Breathing Pattern'**
  String get breathingPattern;

  ///
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get durationMinutes;

  ///
  ///
  /// In en, this message translates to:
  /// **'Patient Full Name'**
  String get patientFullName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateBirth;

  ///
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  ///
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  ///
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  ///
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  ///
  ///
  /// In en, this message translates to:
  /// **'Relationship with Caregiver'**
  String get relationshipCaregiver;

  ///
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get preferredLanguage;

  ///
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  ///
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  ///
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Name'**
  String get emergencyContactName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Phone'**
  String get emergencyContactPhone;

  ///
  ///
  /// In en, this message translates to:
  /// **'You completed {arg1} of {arg2} tasks today!'**
  String completedTasksToday(String arg1, String arg2);

  ///
  ///
  /// In en, this message translates to:
  /// **'No routine tasks set up yet.'**
  String get noRoutineTasksSetUpYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Delete Patient?'**
  String get deletePatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'Maximum of {arg1} patients reached.'**
  String maximumPatientsReached(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'No patients added yet.\\nTap \"Add Patient\" to get started.'**
  String get noPatientsAddedYetNtapAdd;

  ///
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  ///
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  ///
  ///
  /// In en, this message translates to:
  /// **'Caregiver Registration'**
  String get caregiverRegistration;

  ///
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  ///
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  ///
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  ///
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get alreadyHaveAccountSign;

  ///
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  ///
  ///
  /// In en, this message translates to:
  /// **'No description added yet.'**
  String get noDescriptionAddedYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Delete Memory?'**
  String get deleteMemory;

  ///
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{arg1}\"? This cannot be undone.'**
  String sureWantDeleteCannotUndone(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'No memories added yet.\\nTap \"Add Memory\" to get started.'**
  String get noMemoriesAddedYetNtapAdd;

  ///
  ///
  /// In en, this message translates to:
  /// **'Who Is This?'**
  String get who;

  ///
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get scanning;

  ///
  ///
  /// In en, this message translates to:
  /// **'Match found'**
  String get matchFound;

  ///
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get scanAgain;

  ///
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a match for this person.'**
  String get weCouldntFindMatchPerson;

  ///
  ///
  /// In en, this message translates to:
  /// **'Open Location Settings'**
  String get openLocationSettings;

  ///
  ///
  /// In en, this message translates to:
  /// **'Outside your safe zones'**
  String get outsideSafeZones;

  ///
  ///
  /// In en, this message translates to:
  /// **'It is currently'**
  String get currently;

  ///
  ///
  /// In en, this message translates to:
  /// **'Calling…'**
  String get calling;

  ///
  ///
  /// In en, this message translates to:
  /// **'This is a UI placeholder — no call is actually placed.'**
  String get uiPlaceholderNoCallActuallyPlaced;

  ///
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memories;

  ///
  ///
  /// In en, this message translates to:
  /// **'Today\'s Tasks'**
  String get todaysTasks;

  ///
  ///
  /// In en, this message translates to:
  /// **'Calming Items'**
  String get calmingItems;

  ///
  ///
  /// In en, this message translates to:
  /// **'Completed Today'**
  String get completedToday;

  ///
  ///
  /// In en, this message translates to:
  /// **'My Patients'**
  String get myPatients;

  ///
  ///
  /// In en, this message translates to:
  /// **'Memory Page'**
  String get memoryPage;

  ///
  ///
  /// In en, this message translates to:
  /// **'Calming Page'**
  String get calmingPage;

  ///
  ///
  /// In en, this message translates to:
  /// **'Routine Page'**
  String get routinePage;

  ///
  ///
  /// In en, this message translates to:
  /// **'Patient Profile'**
  String get patientProfile;

  ///
  ///
  /// In en, this message translates to:
  /// **'Safe Zone'**
  String get safeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Safe Zones'**
  String get safeZones;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Routine Task'**
  String get addRoutineTask;

  ///
  ///
  /// In en, this message translates to:
  /// **'My Memories'**
  String get myMemories;

  ///
  ///
  /// In en, this message translates to:
  /// **'Calm Down'**
  String get calmDown;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get addMemory;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Calming Item'**
  String get addCalmingItem;

  ///
  ///
  /// In en, this message translates to:
  /// **'Edit Calming Item'**
  String get editCalmingItem;

  ///
  ///
  /// In en, this message translates to:
  /// **'Edit Memory'**
  String get editMemory;

  ///
  ///
  /// In en, this message translates to:
  /// **'Edit Routine Task'**
  String get editRoutineTask;

  ///
  ///
  /// In en, this message translates to:
  /// **'Breathe In'**
  String get breatheIn;

  ///
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get hold;

  ///
  ///
  /// In en, this message translates to:
  /// **'Breathe Out'**
  String get breatheOut;

  ///
  ///
  /// In en, this message translates to:
  /// **'My Routine'**
  String get myRoutine;

  ///
  ///
  /// In en, this message translates to:
  /// **'No reminders'**
  String get noReminders;

  ///
  ///
  /// In en, this message translates to:
  /// **'Next reminder'**
  String get nextReminder;

  ///
  ///
  /// In en, this message translates to:
  /// **'Where Am I'**
  String get whereAmI;

  ///
  ///
  /// In en, this message translates to:
  /// **'Call Caregiver'**
  String get callCaregiver;

  ///
  ///
  /// In en, this message translates to:
  /// **'4 sec'**
  String get sec;

  ///
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  ///
  ///
  /// In en, this message translates to:
  /// **'Breathing Exercise'**
  String get breathingExercise;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  ///
  ///
  /// In en, this message translates to:
  /// **'No active patient yet — add one from \"My Patients\".'**
  String get noActivePatientYetAddOne;

  ///
  ///
  /// In en, this message translates to:
  /// **'fullName'**
  String get fullname;

  ///
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  ///
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get preferredLanguageLabel;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add a patient first from \"My Patients\".'**
  String get addPatientFirstFromMyPatients;

  ///
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get there;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutMenuItem;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sign up succeeded but no user id was returned.'**
  String get signUpSucceededButNoUser;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Name can only contain letters'**
  String get nameOnlyContainLetters;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get enterEmail;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  ///
  ///
  /// In en, this message translates to:
  /// **'Phone can only contain numbers and a leading +'**
  String get phoneOnlyContainNumbersLeading;

  ///
  ///
  /// In en, this message translates to:
  /// **'Select Date of Birth'**
  String get selectDateBirth;

  ///
  ///
  /// In en, this message translates to:
  /// **'Caregiver must be at least 18 years old'**
  String get caregiverMustLeastYearsOld;

  ///
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMustLeastCharacters;

  ///
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoMatch;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter patient\\\'s name'**
  String get enterPatientsName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get medication;

  ///
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get meal;

  ///
  ///
  /// In en, this message translates to:
  /// **'Hygiene'**
  String get hygiene;

  ///
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  ///
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get appointment;

  ///
  ///
  /// In en, this message translates to:
  /// **'Memory Care'**
  String get memoryCare;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Patient'**
  String get addPatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'Edit Patient'**
  String get editPatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Safe Zone'**
  String get addSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Edit Safe Zone'**
  String get editSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Set Safe Zone'**
  String get setSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTask;

  ///
  ///
  /// In en, this message translates to:
  /// **'Save Item'**
  String get saveItem;

  ///
  ///
  /// In en, this message translates to:
  /// **'Save Memory'**
  String get saveMemory;

  ///
  ///
  /// In en, this message translates to:
  /// **'Save Patient'**
  String get savePatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'Update Patient'**
  String get updatePatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'Save Safe Zone'**
  String get saveSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Save Task'**
  String get saveTask;

  ///
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  ///
  ///
  /// In en, this message translates to:
  /// **'Address not found'**
  String get addressFound;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not search that address'**
  String get couldSearchThatAddress;

  ///
  ///
  /// In en, this message translates to:
  /// **'Please name this safe zone'**
  String get pleaseNameSafeZone;

  ///
  ///
  /// In en, this message translates to:
  /// **'Search an address…'**
  String get searchAddress;

  ///
  ///
  /// In en, this message translates to:
  /// **'Zone name (e.g. Home)'**
  String get zoneNameEGHome;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not delete {arg1} — check your connection and try again.'**
  String couldDeleteCheckConnectionTryAgain(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not select {arg1} — check your connection and try again.'**
  String couldSelectCheckConnectionTryAgain(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1} is now the active patient.'**
  String nowActivePatient(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Access denied loading patients. Check your Firestore security rules.'**
  String get accessDeniedLoadingPatientsCheckFirestore;

  ///
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your internet connection and try again.'**
  String get couldntReachServerCheckInternetConnection;

  ///
  ///
  /// In en, this message translates to:
  /// **'Firestore error ({arg1}). Tap to retry.'**
  String firestoreErrorTapRetry(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading patients. Tap to retry.'**
  String get somethingWentWrongLoadingPatientsTap;

  ///
  ///
  /// In en, this message translates to:
  /// **'Please sign in again first.'**
  String get pleaseSignAgainFirst;

  ///
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out. Please sign in again to see your patients.'**
  String get youreSignedOutPleaseSignAgain;

  ///
  ///
  /// In en, this message translates to:
  /// **'This removes {arg1} and all their data (memories, routines, calming items) from this app. This cannot be undone.'**
  String removesAllTheirDataMemoriesRoutines(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Selecting a Patient'**
  String get selectingPatient;

  ///
  ///
  /// In en, this message translates to:
  /// **'No patient found for this caregiver yet.'**
  String get noPatientFoundCaregiverYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get enterTitle;

  ///
  ///
  /// In en, this message translates to:
  /// **'Upload an audio file.'**
  String get uploadAudioFile;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not save item: {arg1}'**
  String couldSaveItem(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. 3'**
  String get eG;

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Deep Breathing'**
  String get eGDeepBreathing;

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Ocean Waves'**
  String get eGOceanWaves;

  ///
  ///
  /// In en, this message translates to:
  /// **'Audio file added'**
  String get audioFileAdded;

  ///
  ///
  /// In en, this message translates to:
  /// **'Tap to upload audio file'**
  String get tapUploadAudioFile;

  ///
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to record.'**
  String get microphonePermissionRequiredRecord;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get enterMemoryName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not save memory: {arg1}'**
  String couldSaveMemory(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Sarah'**
  String get eGSarah;

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Daughter, Favorite place'**
  String get eGDaughterFavoritePlace;

  ///
  ///
  /// In en, this message translates to:
  /// **'Write a short, simple description the patient will hear/read...'**
  String get writeShortSimpleDescriptionPatientHear;

  ///
  ///
  /// In en, this message translates to:
  /// **'No face was detected in this photo, so \"Who Is This?\" won\'t be able to recognize this person by face. The memory can still be saved.'**
  String get noFaceWasDetectedPhotoSo;

  ///
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get recording;

  ///
  ///
  /// In en, this message translates to:
  /// **'Recording saved'**
  String get recordingSaved;

  ///
  ///
  /// In en, this message translates to:
  /// **'No recording yet'**
  String get noRecordingYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter a task name.'**
  String get enterTaskName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not save task: {arg1}'**
  String couldSaveTask(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning Medicine'**
  String get eGMorningMedicine;

  ///
  ///
  /// In en, this message translates to:
  /// **'Notification on'**
  String get notificationOn;

  ///
  ///
  /// In en, this message translates to:
  /// **'Notification off'**
  String get notificationOff;

  ///
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{arg1}\"? The patient will no longer be alerted for this area.'**
  String sureWantDeletePatientNoLonger(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Available cameras: '**
  String get availableCameras;

  ///
  ///
  /// In en, this message translates to:
  /// **'No cameras available'**
  String get noCamerasAvailable;

  ///
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t access the camera. Check camera permission and try again.'**
  String get couldntAccessCameraCheckCameraPermission;

  ///
  ///
  /// In en, this message translates to:
  /// **'This device does not have both front and back cameras.'**
  String get deviceDoesHaveBothFrontBack;

  ///
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t switch camera. Please try again.'**
  String get couldntSwitchCameraPleaseTryAgain;

  ///
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrongPleaseTryAgain;

  ///
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  ///
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the person\'s face and tap scan.'**
  String get pointCameraPersonsFaceTapScan;

  ///
  ///
  /// In en, this message translates to:
  /// **'Scan Face'**
  String get scanFace;

  ///
  ///
  /// In en, this message translates to:
  /// **'No voice information is available for this person.'**
  String get noVoiceInformationAvailablePerson;

  ///
  ///
  /// In en, this message translates to:
  /// **'The saved voice recording could not be found.'**
  String get savedVoiceRecordingCouldFound;

  ///
  ///
  /// In en, this message translates to:
  /// **'Error playing voice information: {arg1}'**
  String errorPlayingVoiceInformation(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not play the voice information.'**
  String get couldPlayVoiceInformation;

  ///
  ///
  /// In en, this message translates to:
  /// **'Stop Info'**
  String get stopInfo;

  ///
  ///
  /// In en, this message translates to:
  /// **'Play Info'**
  String get playInfo;

  ///
  ///
  /// In en, this message translates to:
  /// **'No Voice Recording'**
  String get noVoiceRecording;

  ///
  ///
  /// In en, this message translates to:
  /// **'Playing…'**
  String get playing;

  ///
  ///
  /// In en, this message translates to:
  /// **'Play Description'**
  String get playDescription;

  ///
  ///
  /// In en, this message translates to:
  /// **'no description yet'**
  String get noDescriptionYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  ///
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  ///
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  ///
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get goodNight;

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1}, {arg2} {arg3}'**
  String dateLabel(String arg1, String arg2, String arg3);

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1} at {arg2}'**
  String at(String arg1, String arg2, String arg3);

  ///
  ///
  /// In en, this message translates to:
  /// **'You have no upcoming tasks.'**
  String get haveNoUpcomingTasks;

  ///
  ///
  /// In en, this message translates to:
  /// **'Calling {arg1}…'**
  String callingCaregiver(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get whatWouldLikeDo;

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1} · {arg2} min'**
  String min(String arg1, String arg2);

  ///
  ///
  /// In en, this message translates to:
  /// **'your caregiver'**
  String get yourCaregiver;

  ///
  ///
  /// In en, this message translates to:
  /// **'no patient yet'**
  String get noPatientYet;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter patient\'s name'**
  String get enterPatientsNameValidator;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter the relationship'**
  String get enterRelationship;

  ///
  ///
  /// In en, this message translates to:
  /// **'Relationship can only contain letters'**
  String get relationshipOnlyContainLetters;

  ///
  ///
  /// In en, this message translates to:
  /// **'e.g. Son, Daughter, Spouse'**
  String get eGSonDaughterSpouse;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter an emergency contact name'**
  String get enterEmergencyContactName;

  ///
  ///
  /// In en, this message translates to:
  /// **'Enter an emergency contact phone number'**
  String get enterEmergencyContactPhoneNumber;

  ///
  ///
  /// In en, this message translates to:
  /// **'Could not save patient: {arg1}'**
  String couldSavePatient(String arg1);

  ///
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  ///
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  ///
  ///
  /// In en, this message translates to:
  /// **'Location access is needed for this feature to work. Please enable it in your phone\'s Settings.'**
  String get locationAccessNeededFeatureWorkPlease;

  ///
  ///
  /// In en, this message translates to:
  /// **'No patient profile found on this device.'**
  String get noPatientProfileFoundDevice;

  ///
  ///
  /// In en, this message translates to:
  /// **'Something went wrong setting up location tracking. Please try reopening this page.'**
  String get somethingWentWrongSettingUpLocation;

  ///
  ///
  /// In en, this message translates to:
  /// **'Alerts won\'t work while the app is closed or the screen is off. Tap below to allow it all the time.'**
  String get alertsWontWorkWhileAppClosed;

  ///
  ///
  /// In en, this message translates to:
  /// **'You are safe at:'**
  String get safe;

  ///
  ///
  /// In en, this message translates to:
  /// **'You are currently at:'**
  String get currentlyAt;

  ///
  ///
  /// In en, this message translates to:
  /// **'{arg1}:{arg2} {arg3} · {arg4}'**
  String timeWeekdayLabel(
    String arg1,
    String arg2,
    String arg3,
    String arg4,
    String arg5,
  );

  ///
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  ///
  ///
  /// In en, this message translates to:
  /// **'Guided breathing exercise'**
  String get guidedBreathingExercise;

  ///
  ///
  /// In en, this message translates to:
  /// **'Location access is limited to \"While Using the App.\"'**
  String get locationAccessLimitedWhileUsingApp;

  ///
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  ///
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  ///
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  ///
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  ///
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  ///
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  ///
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  ///
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  ///
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  ///
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  ///
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  ///
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  ///
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  ///
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  ///
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get am;

  ///
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get pm;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed: {arg1}'**
  String registrationFailed(String arg1);

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get emergencyContact;

  /// No description provided for @patient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patient;

  /// No description provided for @unnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get unnamed;

  /// No description provided for @noMemoriesAddedYetTapAddMemory.
  ///
  /// In en, this message translates to:
  /// **'No memories added yet.\nTap \"Add Memory\" to get started.'**
  String get noMemoriesAddedYetTapAddMemory;

  /// No description provided for @voiceNoteAdded.
  ///
  /// In en, this message translates to:
  /// **'Voice note added'**
  String get voiceNoteAdded;

  /// No description provided for @noVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'No voice note'**
  String get noVoiceNote;

  /// No description provided for @noPatientsAddedYetTapAddPatient.
  ///
  /// In en, this message translates to:
  /// **'No patients added yet.\nTap \"Add Patient\" to get started.'**
  String get noPatientsAddedYetTapAddPatient;

  /// No description provided for @noSafeZonesSetYetTapAddSafeZone.
  ///
  /// In en, this message translates to:
  /// **'No safe zones set yet.\nTap \"Add Safe Zone\" to set one, like \"Home\".'**
  String get noSafeZonesSetYetTapAddSafeZone;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @tapUploadVideoFile.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload video file'**
  String get tapUploadVideoFile;

  /// No description provided for @videoFileAdded.
  ///
  /// In en, this message translates to:
  /// **'Video file added'**
  String get videoFileAdded;

  /// No description provided for @uploadVideoFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a video file.'**
  String get uploadVideoFile;

  /// No description provided for @invalidAudioFile.
  ///
  /// In en, this message translates to:
  /// **'Please choose an audio file (mp3, wav, m4a, aac, ogg, flac).'**
  String get invalidAudioFile;

  /// No description provided for @invalidVideoFile.
  ///
  /// In en, this message translates to:
  /// **'Please choose a video file (mp4, mov, mkv, webm, 3gp).'**
  String get invalidVideoFile;

  /// No description provided for @couldNotPlayThisFile.
  ///
  /// In en, this message translates to:
  /// **'Could not play this file.'**
  String get couldNotPlayThisFile;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
