// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Demas Theater School';

  @override
  String get home => 'Home';

  @override
  String get navHome => 'Home';

  @override
  String get navLessons => 'Lessons';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navScores => 'Scores';

  @override
  String get navProfile => 'Profile';

  @override
  String get lessons => 'Lessons';

  @override
  String get calendar => 'Schedule';

  @override
  String get scores => 'Scores';

  @override
  String get profile => 'Profile';

  @override
  String get getStarted => 'Get Started';

  @override
  String get logIn => 'Log In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get invitationCode => 'Invitation Code';

  @override
  String get onboardingTitle1 => 'It\'s easy to achieve your goals';

  @override
  String get onboardingSubtitle1 => 'with this learning app';

  @override
  String get skip => 'Skip';

  @override
  String get nextQuestion => 'Next';

  @override
  String get startNewGoal => 'Start new goal';

  @override
  String get seeAll => 'See All';

  @override
  String get dailyTasks => 'Daily Tasks';

  @override
  String get search => 'Search';

  @override
  String get notifications => 'Notifications';

  @override
  String get startLesson => 'Start Lesson';

  @override
  String get lessonLocked => 'Lesson locked';

  @override
  String unlocksAt(String date) {
    return 'Unlocks at $date';
  }

  @override
  String get courseSkills => 'Course skills';

  @override
  String get courseTeacher => 'Course teacher';

  @override
  String duration(int minutes) {
    return '$minutes min';
  }

  @override
  String hours(int hours) {
    return '$hours hours';
  }

  @override
  String get rating => 'Rating';

  @override
  String get myScores => 'My Scores';

  @override
  String get attendancePoints => 'Attendance points';

  @override
  String get gradeScore => 'Grades';

  @override
  String get overallScore => 'Overall';

  @override
  String get myQrCode => 'My QR Code';

  @override
  String get logout => 'Log Out';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get awaitingAssignmentTitle => 'Awaiting Assignment';

  @override
  String get awaitingAssignmentBody =>
      'Your account was created. An admin will assign you to a wave and level soon.';

  @override
  String get announcements => 'Announcements';

  @override
  String get noLessons => 'No lessons';

  @override
  String get noTasks => 'No tasks today';

  @override
  String get noAnnouncements => 'No announcements';

  @override
  String get noScores => 'No scores yet';

  @override
  String get noData => 'No data';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get openLink => 'Open link';

  @override
  String get scanQrHint => 'Show this code to your teacher for attendance';

  @override
  String get scanQrWebHint =>
      'Allow camera access to scan a student QR code, or paste the token from the student\'s profile below.';

  @override
  String get scanQr => 'Scan QR';

  @override
  String get wave => 'Wave';

  @override
  String get description => 'Description';

  @override
  String get locked => 'Locked';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get invalidInvitation => 'Invalid invitation code';

  @override
  String get invalidCredentials => 'Invalid email or password';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get waves => 'Waves';

  @override
  String get levels => 'Levels';

  @override
  String get users => 'Users';

  @override
  String get invitations => 'Invitations';

  @override
  String get grades => 'Grades';

  @override
  String get reports => 'Reports';

  @override
  String get attendance => 'Attendance';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get confirm => 'Confirm';

  @override
  String get createWave => 'Create wave';

  @override
  String get createLevel => 'Create level';

  @override
  String get createLesson => 'Create lesson';

  @override
  String get createInvitation => 'Create invitation';

  @override
  String get level => 'Level';

  @override
  String get lesson => 'Lesson';

  @override
  String get minutes => 'Minutes';

  @override
  String get manualUnlock => 'Manual unlock';

  @override
  String get assignLevel => 'Assign level';

  @override
  String get enrollUser => 'Enroll user';

  @override
  String get filter => 'Filter';

  @override
  String get export => 'Export';

  @override
  String get quiz => 'Quiz';

  @override
  String get test => 'Test';

  @override
  String get addQuestion => 'Add question';

  @override
  String get addOption => 'Add option';

  @override
  String get correct => 'Correct';

  @override
  String get timeRemaining => 'Time remaining';

  @override
  String get success => 'Success';

  @override
  String get onTime => 'On time';

  @override
  String get late => 'Late';

  @override
  String get attendedNoCredit => 'Attended (no credit)';

  @override
  String get user => 'User';

  @override
  String get grade => 'Grade';

  @override
  String get attendanceRecorded => 'Attendance recorded';

  @override
  String get alreadyRecorded => 'Already recorded';

  @override
  String get invalidQr => 'Invalid QR code';

  @override
  String get enterQrManually => 'Enter code manually';

  @override
  String get selectLesson => 'Select lesson';

  @override
  String get materials => 'Materials';

  @override
  String get priority => 'Priority';

  @override
  String get publishedAt => 'Published at';

  @override
  String get globalAnnouncement => 'Global announcement';

  @override
  String get active => 'Active';

  @override
  String get draft => 'Draft';

  @override
  String get archived => 'Archived';

  @override
  String get totalUsers => 'Total users';

  @override
  String get totalWaves => 'Total waves';

  @override
  String get attendanceRate => 'Attendance rate';

  @override
  String get scoreCategories => 'Score categories';

  @override
  String get enterScores => 'Enter scores';

  @override
  String get gradingEnabled => 'Skill grading enabled';

  @override
  String get gradingEnabledHint =>
      'When off, only attendance counts for this lesson';

  @override
  String get selectCategories => 'Select skill categories';

  @override
  String get attendanceCategory => 'Attendance';

  @override
  String get categoryTotal => 'Category total';

  @override
  String get lessonScores => 'Lesson breakdown';

  @override
  String get globalCategories => 'Global categories';

  @override
  String get waveOverrides => 'Wave overrides';

  @override
  String get effectiveCategories => 'Effective categories';

  @override
  String get waveOverride => 'Wave override';

  @override
  String get maxScore => 'Max score';

  @override
  String get weight => 'Weight';

  @override
  String get noCategoriesForLesson =>
      'No skill categories linked to this lesson';

  @override
  String get scoreCategory => 'Score category';

  @override
  String get landingBadge => 'Voice acting & theater training';

  @override
  String get landingHeroTitle => 'Train smarter. Perform stronger.';

  @override
  String get landingHeroSubtitle =>
      'Demas Theater School brings lessons, QR attendance, skill scoring, and progress tracking into one platform for students and instructors.';

  @override
  String get landingPreviewLessons => 'Rich lesson materials & schedules';

  @override
  String get landingPreviewAttendance => 'Instant QR check-in with late rules';

  @override
  String get landingPreviewScores => 'Attendance + skill category breakdown';

  @override
  String get landingStat1Value => '100%';

  @override
  String get landingStat1Label => 'Digital attendance tracking';

  @override
  String get landingStat2Value => 'AR / EN';

  @override
  String get landingStat2Label => 'Bilingual learning experience';

  @override
  String get landingStat3Value => '24/7';

  @override
  String get landingStat3Label => 'Access lessons anytime';

  @override
  String get landingFeatures => 'Platform features';

  @override
  String get landingFeaturesSubtitle =>
      'Everything your theater school needs in one place';

  @override
  String get landingFeature1Title => 'Wave-based cohorts';

  @override
  String get landingFeature1Body =>
      'Organize students into waves and levels with structured progression.';

  @override
  String get landingFeature2Title => 'Interactive lessons';

  @override
  String get landingFeature2Body =>
      'Video, PDF, quizzes, and rich materials for every class.';

  @override
  String get landingFeature3Title => 'Skill scoring';

  @override
  String get landingFeature3Body =>
      'Track movement, reaction, creativity, and attendance per lesson.';

  @override
  String get landingFeature4Title => 'Announcements & reports';

  @override
  String get landingFeature4Body =>
      'Keep students informed and monitor performance with live reports.';

  @override
  String get landingHowItWorks => 'How it works';

  @override
  String get landingStep1 =>
      'Receive your invitation code and create your account';

  @override
  String get landingStep2 =>
      'Get enrolled in a wave and access your lesson schedule';

  @override
  String get landingStep3 =>
      'Attend class with QR scan and complete lesson materials';

  @override
  String get landingStep4 =>
      'Review your scores and track progress across skill categories';

  @override
  String get landingCtaTitle => 'Ready to join the next wave?';

  @override
  String get landingCtaSubtitle =>
      'Create your account with an invitation code and start learning today.';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get completeProfileSubtitle =>
      'Tell us about yourself so the school team can recognize you and assign you to the right wave.';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get age => 'Age';

  @override
  String get phone => 'Phone number';

  @override
  String get address => 'Address';

  @override
  String get gender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get genderPreferNotToSay => 'Prefer not to say';

  @override
  String get selectGender => 'Please select a gender';

  @override
  String get invalidAge => 'Enter a valid age between 5 and 120';

  @override
  String get pendingUsers => 'Pending users';

  @override
  String get noPendingUsers => 'No students are waiting for wave assignment';

  @override
  String get profileIncomplete => 'Profile not completed yet';

  @override
  String get assignWaveLevel => 'Assign wave & level';

  @override
  String get createUser => 'Create account';

  @override
  String get createUserSubtitle =>
      'Create a student or admin account. Students will complete their profile after first login.';

  @override
  String get accountType => 'Account type';

  @override
  String get studentAccount => 'Student';

  @override
  String get adminAccount => 'Administrator';

  @override
  String get pendingAssignmentTitle => 'Waiting for your wave';

  @override
  String get pendingAssignmentBody =>
      'Your profile is saved. An administrator will assign you to a wave and level soon. You will get access to lessons once assigned.';

  @override
  String get userDetails => 'User details';

  @override
  String get profileComplete => 'Profile complete';
}
