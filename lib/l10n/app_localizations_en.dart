// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String radiusM(String arg1) {
    return 'Radius: $arg1 m';
  }

  @override
  String get close => 'Close';

  @override
  String get signOut => 'Sign Out?';

  @override
  String get sureWantSignOut => 'Are you sure you want to sign out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get signOutButton => 'Sign Out';

  @override
  String hello(String arg1) {
    return 'Hello, $arg1';
  }

  @override
  String caringFor(String arg1) {
    return 'Caring for $arg1';
  }

  @override
  String get manage => 'Manage';

  @override
  String get signIn => 'Sign In';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get logIn => 'Log In';

  @override
  String get deleteSafeZone => 'Delete Safe Zone?';

  @override
  String get delete => 'Delete';

  @override
  String get noSafeZonesSetYetNtap =>
      'No safe zones set yet.\\nTap \"Add Safe Zone\" to set one, like \"Home\".';

  @override
  String radiusMetersLabel(String arg1) {
    return 'Radius: $arg1 m';
  }

  @override
  String get task => 'Task';

  @override
  String get category => 'Category';

  @override
  String get time => 'Time';

  @override
  String get change => 'Change';

  @override
  String get repeatDaily => 'Repeat Daily';

  @override
  String get taskRepeatsEveryDayTime => 'Task repeats every day at this time';

  @override
  String get sendNotification => 'Send Notification';

  @override
  String get patientGetsReminderAlert => 'Patient gets a reminder alert';

  @override
  String get noMemoriesAddedYet => 'No memories added yet.';

  @override
  String text(String arg1, String arg2, String arg3) {
    return '$arg1 · $arg2';
  }

  @override
  String get snoozeMin => 'Snooze 5 min';

  @override
  String get done => 'Done';

  @override
  String get chooseSomethingHelpFeelRelaxed =>
      'Choose something to help you feel relaxed.';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get checkingPhoto => 'Checking photo…';

  @override
  String get tapAddPhoto => 'Tap to add a photo';

  @override
  String get name => 'Name';

  @override
  String get relationCategory => 'Relation / Category';

  @override
  String get description => 'Description';

  @override
  String get voiceDescription => 'Voice Description';

  @override
  String get recordVoiceDescribingPhotoPatientHear =>
      'Record your voice describing this photo — the patient will hear it.';

  @override
  String get type => 'Type';

  @override
  String get title => 'Title';

  @override
  String get uploadFile => 'Upload File';

  @override
  String get breathingPattern => 'Breathing Pattern';

  @override
  String get durationMinutes => 'Duration (minutes)';

  @override
  String get patientFullName => 'Patient Full Name';

  @override
  String get dateBirth => 'Date of Birth';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get relationshipCaregiver => 'Relationship with Caregiver';

  @override
  String get preferredLanguage => 'Preferred Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get emergencyContactName => 'Emergency Contact Name';

  @override
  String get emergencyContactPhone => 'Emergency Contact Phone';

  @override
  String completedTasksToday(String arg1, String arg2) {
    return 'You completed $arg1 of $arg2 tasks today!';
  }

  @override
  String get noRoutineTasksSetUpYet => 'No routine tasks set up yet.';

  @override
  String get deletePatient => 'Delete Patient?';

  @override
  String maximumPatientsReached(String arg1) {
    return 'Maximum of $arg1 patients reached.';
  }

  @override
  String get noPatientsAddedYetNtapAdd =>
      'No patients added yet.\\nTap \"Add Patient\" to get started.';

  @override
  String get active => 'Active';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get caregiverRegistration => 'Caregiver Registration';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get register => 'Register';

  @override
  String get alreadyHaveAccountSign => 'Already have an account? Sign In';

  @override
  String get about => 'About';

  @override
  String get noDescriptionAddedYet => 'No description added yet.';

  @override
  String get deleteMemory => 'Delete Memory?';

  @override
  String sureWantDeleteCannotUndone(String arg1) {
    return 'Are you sure you want to delete \"$arg1\"? This cannot be undone.';
  }

  @override
  String get noMemoriesAddedYetNtapAdd =>
      'No memories added yet.\\nTap \"Add Memory\" to get started.';

  @override
  String get who => 'Who Is This?';

  @override
  String get scanning => 'Scanning…';

  @override
  String get matchFound => 'Match found';

  @override
  String get scanAgain => 'Scan Again';

  @override
  String get weCouldntFindMatchPerson =>
      'We couldn\'t find a match for this person.';

  @override
  String get openLocationSettings => 'Open Location Settings';

  @override
  String get outsideSafeZones => 'Outside your safe zones';

  @override
  String get currently => 'It is currently';

  @override
  String get calling => 'Calling…';

  @override
  String get uiPlaceholderNoCallActuallyPlaced =>
      'This is a UI placeholder — no call is actually placed.';

  @override
  String get memories => 'Memories';

  @override
  String get todaysTasks => 'Today\'s Tasks';

  @override
  String get calmingItems => 'Calming Items';

  @override
  String get completedToday => 'Completed Today';

  @override
  String get myPatients => 'My Patients';

  @override
  String get memoryPage => 'Memory Page';

  @override
  String get calmingPage => 'Calming Page';

  @override
  String get routinePage => 'Routine Page';

  @override
  String get patientProfile => 'Patient Profile';

  @override
  String get safeZone => 'Safe Zone';

  @override
  String get safeZones => 'Safe Zones';

  @override
  String get addRoutineTask => 'Add Routine Task';

  @override
  String get myMemories => 'My Memories';

  @override
  String get calmDown => 'Calm Down';

  @override
  String get addMemory => 'Add Memory';

  @override
  String get addCalmingItem => 'Add Calming Item';

  @override
  String get editCalmingItem => 'Edit Calming Item';

  @override
  String get editMemory => 'Edit Memory';

  @override
  String get editRoutineTask => 'Edit Routine Task';

  @override
  String get breatheIn => 'Breathe In';

  @override
  String get hold => 'Hold';

  @override
  String get breatheOut => 'Breathe Out';

  @override
  String get myRoutine => 'My Routine';

  @override
  String get noReminders => 'No reminders';

  @override
  String get nextReminder => 'Next reminder';

  @override
  String get whereAmI => 'Where Am I';

  @override
  String get callCaregiver => 'Call Caregiver';

  @override
  String get sec => '4 sec';

  @override
  String get music => 'Music';

  @override
  String get sound => 'Sound';

  @override
  String get breathingExercise => 'Breathing Exercise';

  @override
  String get addItem => 'Add Item';

  @override
  String get noActivePatientYetAddOne =>
      'No active patient yet — add one from \"My Patients\".';

  @override
  String get fullname => 'fullName';

  @override
  String get relationship => 'Relationship';

  @override
  String get preferredLanguageLabel => 'Preferred language';

  @override
  String get addPatientFirstFromMyPatients =>
      'Add a patient first from \"My Patients\".';

  @override
  String get there => 'there';

  @override
  String get signOutMenuItem => 'Sign out';

  @override
  String get signUpSucceededButNoUser =>
      'Sign up succeeded but no user id was returned.';

  @override
  String get enterName => 'Enter your name';

  @override
  String get nameOnlyContainLetters => 'Name can only contain letters';

  @override
  String get enterEmail => 'Enter email';

  @override
  String get enterPhoneNumber => 'Enter phone number';

  @override
  String get phoneOnlyContainNumbersLeading =>
      'Phone can only contain numbers and a leading +';

  @override
  String get selectDateBirth => 'Select Date of Birth';

  @override
  String get caregiverMustLeastYearsOld =>
      'Caregiver must be at least 18 years old';

  @override
  String get passwordMustLeastCharacters =>
      'Password must be at least 6 characters';

  @override
  String get passwordsDoMatch => 'Passwords do not match';

  @override
  String get enterPatientsName => 'Enter patient\\\'s name';

  @override
  String get medication => 'Medication';

  @override
  String get meal => 'Meal';

  @override
  String get hygiene => 'Hygiene';

  @override
  String get exercise => 'Exercise';

  @override
  String get appointment => 'Appointment';

  @override
  String get memoryCare => 'Memory Care';

  @override
  String get addPatient => 'Add Patient';

  @override
  String get editPatient => 'Edit Patient';

  @override
  String get addSafeZone => 'Add Safe Zone';

  @override
  String get editSafeZone => 'Edit Safe Zone';

  @override
  String get setSafeZone => 'Set Safe Zone';

  @override
  String get addTask => 'Add Task';

  @override
  String get saveItem => 'Save Item';

  @override
  String get saveMemory => 'Save Memory';

  @override
  String get savePatient => 'Save Patient';

  @override
  String get updatePatient => 'Update Patient';

  @override
  String get saveSafeZone => 'Save Safe Zone';

  @override
  String get saveTask => 'Save Task';

  @override
  String get saving => 'Saving…';

  @override
  String get addressFound => 'Address not found';

  @override
  String get couldSearchThatAddress => 'Could not search that address';

  @override
  String get pleaseNameSafeZone => 'Please name this safe zone';

  @override
  String get searchAddress => 'Search an address…';

  @override
  String get zoneNameEGHome => 'Zone name (e.g. Home)';

  @override
  String couldDeleteCheckConnectionTryAgain(String arg1) {
    return 'Could not delete $arg1 — check your connection and try again.';
  }

  @override
  String couldSelectCheckConnectionTryAgain(String arg1) {
    return 'Could not select $arg1 — check your connection and try again.';
  }

  @override
  String nowActivePatient(String arg1) {
    return '$arg1 is now the active patient.';
  }

  @override
  String get accessDeniedLoadingPatientsCheckFirestore =>
      'Access denied loading patients. Check your Firestore security rules.';

  @override
  String get couldntReachServerCheckInternetConnection =>
      'Couldn\'t reach the server. Check your internet connection and try again.';

  @override
  String firestoreErrorTapRetry(String arg1) {
    return 'Firestore error ($arg1). Tap to retry.';
  }

  @override
  String get somethingWentWrongLoadingPatientsTap =>
      'Something went wrong loading patients. Tap to retry.';

  @override
  String get pleaseSignAgainFirst => 'Please sign in again first.';

  @override
  String get youreSignedOutPleaseSignAgain =>
      'You\'re signed out. Please sign in again to see your patients.';

  @override
  String removesAllTheirDataMemoriesRoutines(String arg1) {
    return 'This removes $arg1 and all their data (memories, routines, calming items) from this app. This cannot be undone.';
  }

  @override
  String get selectingPatient => 'Selecting a Patient';

  @override
  String get noPatientFoundCaregiverYet =>
      'No patient found for this caregiver yet.';

  @override
  String get enterTitle => 'Enter a title.';

  @override
  String get uploadAudioFile => 'Upload an audio file.';

  @override
  String couldSaveItem(String arg1) {
    return 'Could not save item: $arg1';
  }

  @override
  String get eG => 'e.g. 3';

  @override
  String get eGDeepBreathing => 'e.g. Deep Breathing';

  @override
  String get eGOceanWaves => 'e.g. Ocean Waves';

  @override
  String get audioFileAdded => 'Audio file added';

  @override
  String get tapUploadAudioFile => 'Tap to upload audio file';

  @override
  String get microphonePermissionRequiredRecord =>
      'Microphone permission is required to record.';

  @override
  String get enterMemoryName => 'Enter a name.';

  @override
  String couldSaveMemory(String arg1) {
    return 'Could not save memory: $arg1';
  }

  @override
  String get eGSarah => 'e.g. Sarah';

  @override
  String get eGDaughterFavoritePlace => 'e.g. Daughter, Favorite place';

  @override
  String get writeShortSimpleDescriptionPatientHear =>
      'Write a short, simple description the patient will hear/read...';

  @override
  String get noFaceWasDetectedPhotoSo =>
      'No face was detected in this photo, so \"Who Is This?\" won\'t be able to recognize this person by face. The memory can still be saved.';

  @override
  String get recording => 'Recording…';

  @override
  String get recordingSaved => 'Recording saved';

  @override
  String get noRecordingYet => 'No recording yet';

  @override
  String get enterTaskName => 'Enter a task name.';

  @override
  String couldSaveTask(String arg1) {
    return 'Could not save task: $arg1';
  }

  @override
  String get eGMorningMedicine => 'e.g. Morning Medicine';

  @override
  String get notificationOn => 'Notification on';

  @override
  String get notificationOff => 'Notification off';

  @override
  String sureWantDeletePatientNoLonger(String arg1) {
    return 'Are you sure you want to delete \"$arg1\"? The patient will no longer be alerted for this area.';
  }

  @override
  String get availableCameras => 'Available cameras: ';

  @override
  String get noCamerasAvailable => 'No cameras available';

  @override
  String get couldntAccessCameraCheckCameraPermission =>
      'Couldn\'t access the camera. Check camera permission and try again.';

  @override
  String get deviceDoesHaveBothFrontBack =>
      'This device does not have both front and back cameras.';

  @override
  String get couldntSwitchCameraPleaseTryAgain =>
      'Couldn\'t switch camera. Please try again.';

  @override
  String get somethingWentWrongPleaseTryAgain =>
      'Something went wrong. Please try again.';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get pointCameraPersonsFaceTapScan =>
      'Point the camera at the person\'s face and tap scan.';

  @override
  String get scanFace => 'Scan Face';

  @override
  String get noVoiceInformationAvailablePerson =>
      'No voice information is available for this person.';

  @override
  String get savedVoiceRecordingCouldFound =>
      'The saved voice recording could not be found.';

  @override
  String errorPlayingVoiceInformation(String arg1) {
    return 'Error playing voice information: $arg1';
  }

  @override
  String get couldPlayVoiceInformation =>
      'Could not play the voice information.';

  @override
  String get stopInfo => 'Stop Info';

  @override
  String get playInfo => 'Play Info';

  @override
  String get noVoiceRecording => 'No Voice Recording';

  @override
  String get playing => 'Playing…';

  @override
  String get playDescription => 'Play Description';

  @override
  String get noDescriptionYet => 'no description yet';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get goodNight => 'Good night';

  @override
  String dateLabel(String arg1, String arg2, String arg3) {
    return '$arg1, $arg2 $arg3';
  }

  @override
  String at(String arg1, String arg2, String arg3) {
    return '$arg1 at $arg2';
  }

  @override
  String get haveNoUpcomingTasks => 'You have no upcoming tasks.';

  @override
  String callingCaregiver(String arg1) {
    return 'Calling $arg1…';
  }

  @override
  String get whatWouldLikeDo => 'What would you like to do?';

  @override
  String min(String arg1, String arg2) {
    return '$arg1 · $arg2 min';
  }

  @override
  String get yourCaregiver => 'your caregiver';

  @override
  String get noPatientYet => 'no patient yet';

  @override
  String get enterPatientsNameValidator => 'Enter patient\'s name';

  @override
  String get enterRelationship => 'Enter the relationship';

  @override
  String get relationshipOnlyContainLetters =>
      'Relationship can only contain letters';

  @override
  String get eGSonDaughterSpouse => 'e.g. Son, Daughter, Spouse';

  @override
  String get enterEmergencyContactName => 'Enter an emergency contact name';

  @override
  String get enterEmergencyContactPhoneNumber =>
      'Enter an emergency contact phone number';

  @override
  String couldSavePatient(String arg1) {
    return 'Could not save patient: $arg1';
  }

  @override
  String get emailRequired => 'Email is required';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get locationAccessNeededFeatureWorkPlease =>
      'Location access is needed for this feature to work. Please enable it in your phone\'s Settings.';

  @override
  String get noPatientProfileFoundDevice =>
      'No patient profile found on this device.';

  @override
  String get somethingWentWrongSettingUpLocation =>
      'Something went wrong setting up location tracking. Please try reopening this page.';

  @override
  String get alertsWontWorkWhileAppClosed =>
      'Alerts won\'t work while the app is closed or the screen is off. Tap below to allow it all the time.';

  @override
  String get safe => 'You are safe at:';

  @override
  String get currentlyAt => 'You are currently at:';

  @override
  String timeWeekdayLabel(
    String arg1,
    String arg2,
    String arg3,
    String arg4,
    String arg5,
  ) {
    return '$arg1:$arg2 $arg3 · $arg4';
  }

  @override
  String get ready => 'Ready';

  @override
  String get guidedBreathingExercise => 'Guided breathing exercise';

  @override
  String get locationAccessLimitedWhileUsingApp =>
      'Location access is limited to \"While Using the App.\"';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String registrationFailed(String arg1) {
    return 'Registration failed: $arg1';
  }

  @override
  String get emergencyContact => 'Emergency contact';

  @override
  String get patient => 'Patient';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get noMemoriesAddedYetTapAddMemory =>
      'No memories added yet.\nTap \"Add Memory\" to get started.';

  @override
  String get voiceNoteAdded => 'Voice note added';

  @override
  String get noVoiceNote => 'No voice note';

  @override
  String get noPatientsAddedYetTapAddPatient =>
      'No patients added yet.\nTap \"Add Patient\" to get started.';

  @override
  String get noSafeZonesSetYetTapAddSafeZone =>
      'No safe zones set yet.\nTap \"Add Safe Zone\" to set one, like \"Home\".';

  @override
  String get stop => 'Stop';

  @override
  String get record => 'Record';

  @override
  String get audio => 'Audio';

  @override
  String get video => 'Video';

  @override
  String get tapUploadVideoFile => 'Tap to upload video file';

  @override
  String get videoFileAdded => 'Video file added';

  @override
  String get uploadVideoFile => 'Upload a video file.';

  @override
  String get invalidAudioFile =>
      'Please choose an audio file (mp3, wav, m4a, aac, ogg, flac).';

  @override
  String get invalidVideoFile =>
      'Please choose a video file (mp4, mov, mkv, webm, 3gp).';

  @override
  String get couldNotPlayThisFile => 'Could not play this file.';
}
