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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدرسة ديماس للمسرح'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس'**
  String get navLessons;

  /// No description provided for @navCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get navCalendar;

  /// No description provided for @navScores.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get navScores;

  /// No description provided for @navProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف'**
  String get navProfile;

  /// No description provided for @lessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس'**
  String get lessons;

  /// No description provided for @calendar.
  ///
  /// In ar, this message translates to:
  /// **'جدول الدروس'**
  String get calendar;

  /// No description provided for @scores.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get scores;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @getStarted.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get getStarted;

  /// No description provided for @logIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @invitationCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدعوة'**
  String get invitationCode;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ar, this message translates to:
  /// **'من السهل تحقيق أهدافك'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In ar, this message translates to:
  /// **'مع تطبيق التعلم هذا'**
  String get onboardingSubtitle1;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @nextQuestion.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextQuestion;

  /// No description provided for @startNewGoal.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ هدفاً جديداً'**
  String get startNewGoal;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @dailyTasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام اليومية'**
  String get dailyTasks;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @startLesson.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس'**
  String get startLesson;

  /// No description provided for @lessonLocked.
  ///
  /// In ar, this message translates to:
  /// **'الدرس مقفل'**
  String get lessonLocked;

  /// No description provided for @unlocksAt.
  ///
  /// In ar, this message translates to:
  /// **'يُفتح في {date}'**
  String unlocksAt(String date);

  /// No description provided for @courseSkills.
  ///
  /// In ar, this message translates to:
  /// **'مهارات الدرس'**
  String get courseSkills;

  /// No description provided for @courseTeacher.
  ///
  /// In ar, this message translates to:
  /// **'مدرس الدرس'**
  String get courseTeacher;

  /// No description provided for @duration.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String duration(int minutes);

  /// No description provided for @hours.
  ///
  /// In ar, this message translates to:
  /// **'{hours} ساعة'**
  String hours(int hours);

  /// No description provided for @rating.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get rating;

  /// No description provided for @myScores.
  ///
  /// In ar, this message translates to:
  /// **'درجاتي'**
  String get myScores;

  /// No description provided for @attendancePoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الحضور'**
  String get attendancePoints;

  /// No description provided for @gradeScore.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get gradeScore;

  /// No description provided for @overallScore.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get overallScore;

  /// No description provided for @myQrCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR الخاص بي'**
  String get myQrCode;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @awaitingAssignmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار التعيين'**
  String get awaitingAssignmentTitle;

  /// No description provided for @awaitingAssignmentBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء حسابك بنجاح. سيتم تعيينك في موجة ومستوى من قبل الإدارة قريباً.'**
  String get awaitingAssignmentBody;

  /// No description provided for @announcements.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات'**
  String get announcements;

  /// No description provided for @noLessons.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دروس'**
  String get noLessons;

  /// No description provided for @noTasks.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام اليوم'**
  String get noTasks;

  /// No description provided for @noAnnouncements.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إعلانات'**
  String get noAnnouncements;

  /// No description provided for @noScores.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد درجات بعد'**
  String get noScores;

  /// No description provided for @noData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get noData;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ. حاول مرة أخرى.'**
  String get errorGeneric;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get loading;

  /// No description provided for @openLink.
  ///
  /// In ar, this message translates to:
  /// **'فتح الرابط'**
  String get openLink;

  /// No description provided for @scanQrHint.
  ///
  /// In ar, this message translates to:
  /// **'اعرض هذا الرمز للمدرس عند الحضور'**
  String get scanQrHint;

  /// No description provided for @scanQrWebHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالوصول للكاميرا لمسح رمز الطالب، أو الصق الرمز من ملف الطالب أدناه.'**
  String get scanQrWebHint;

  /// No description provided for @scanQr.
  ///
  /// In ar, this message translates to:
  /// **'مسح QR'**
  String get scanQr;

  /// No description provided for @wave.
  ///
  /// In ar, this message translates to:
  /// **'الموجة'**
  String get wave;

  /// No description provided for @description.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get description;

  /// No description provided for @locked.
  ///
  /// In ar, this message translates to:
  /// **'مقفل'**
  String get locked;

  /// No description provided for @unlocked.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get unlocked;

  /// No description provided for @invalidInvitation.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدعوة غير صالح'**
  String get invalidInvitation;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غير صحيحة'**
  String get invalidCredentials;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك'**
  String get welcomeBack;

  /// No description provided for @adminDashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الإدارة'**
  String get adminDashboard;

  /// No description provided for @waves.
  ///
  /// In ar, this message translates to:
  /// **'الموجات'**
  String get waves;

  /// No description provided for @levels.
  ///
  /// In ar, this message translates to:
  /// **'المستويات'**
  String get levels;

  /// No description provided for @users.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get users;

  /// No description provided for @invitations.
  ///
  /// In ar, this message translates to:
  /// **'الدعوات'**
  String get invitations;

  /// No description provided for @grades.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get grades;

  /// No description provided for @reports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get reports;

  /// No description provided for @attendance.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get attendance;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @createWave.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء موجة'**
  String get createWave;

  /// No description provided for @createLevel.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مستوى'**
  String get createLevel;

  /// No description provided for @createLesson.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء درس'**
  String get createLesson;

  /// No description provided for @createInvitation.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء دعوة'**
  String get createInvitation;

  /// No description provided for @level.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get level;

  /// No description provided for @lesson.
  ///
  /// In ar, this message translates to:
  /// **'الدرس'**
  String get lesson;

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'الدقائق'**
  String get minutes;

  /// No description provided for @manualUnlock.
  ///
  /// In ar, this message translates to:
  /// **'فتح يدوي'**
  String get manualUnlock;

  /// No description provided for @assignLevel.
  ///
  /// In ar, this message translates to:
  /// **'تعيين المستوى'**
  String get assignLevel;

  /// No description provided for @enrollUser.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المستخدم'**
  String get enrollUser;

  /// No description provided for @filter.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get filter;

  /// No description provided for @export.
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get export;

  /// No description provided for @quiz.
  ///
  /// In ar, this message translates to:
  /// **'اختبار'**
  String get quiz;

  /// No description provided for @test.
  ///
  /// In ar, this message translates to:
  /// **'اختبار'**
  String get test;

  /// No description provided for @addQuestion.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سؤال'**
  String get addQuestion;

  /// No description provided for @addOption.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خيار'**
  String get addOption;

  /// No description provided for @correct.
  ///
  /// In ar, this message translates to:
  /// **'صحيح'**
  String get correct;

  /// No description provided for @timeRemaining.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المتبقي'**
  String get timeRemaining;

  /// No description provided for @success.
  ///
  /// In ar, this message translates to:
  /// **'تم بنجاح'**
  String get success;

  /// No description provided for @onTime.
  ///
  /// In ar, this message translates to:
  /// **'في الوقت'**
  String get onTime;

  /// No description provided for @late.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get late;

  /// No description provided for @attendedNoCredit.
  ///
  /// In ar, this message translates to:
  /// **'حاضر بدون نقاط'**
  String get attendedNoCredit;

  /// No description provided for @user.
  ///
  /// In ar, this message translates to:
  /// **'المستخدم'**
  String get user;

  /// No description provided for @grade.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة'**
  String get grade;

  /// No description provided for @attendanceRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الحضور'**
  String get attendanceRecorded;

  /// No description provided for @alreadyRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم التسجيل مسبقاً'**
  String get alreadyRecorded;

  /// No description provided for @invalidQr.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR غير صالح'**
  String get invalidQr;

  /// No description provided for @enterQrManually.
  ///
  /// In ar, this message translates to:
  /// **'إدخال الرمز يدوياً'**
  String get enterQrManually;

  /// No description provided for @selectLesson.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدرس'**
  String get selectLesson;

  /// No description provided for @materials.
  ///
  /// In ar, this message translates to:
  /// **'المواد'**
  String get materials;

  /// No description provided for @priority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get priority;

  /// No description provided for @publishedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النشر'**
  String get publishedAt;

  /// No description provided for @globalAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'إعلان عام'**
  String get globalAnnouncement;

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get active;

  /// No description provided for @draft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get draft;

  /// No description provided for @archived.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشف'**
  String get archived;

  /// No description provided for @totalUsers.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المستخدمين'**
  String get totalUsers;

  /// No description provided for @totalWaves.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الموجات'**
  String get totalWaves;

  /// No description provided for @attendanceRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الحضور'**
  String get attendanceRate;

  /// No description provided for @scoreCategories.
  ///
  /// In ar, this message translates to:
  /// **'فئات التقييم'**
  String get scoreCategories;

  /// No description provided for @enterScores.
  ///
  /// In ar, this message translates to:
  /// **'إدخال الدرجات'**
  String get enterScores;

  /// No description provided for @gradingEnabled.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل تقييم المهارات'**
  String get gradingEnabled;

  /// No description provided for @gradingEnabledHint.
  ///
  /// In ar, this message translates to:
  /// **'عند الإيقاف، يُحتسب الحضور فقط لهذا الدرس'**
  String get gradingEnabledHint;

  /// No description provided for @selectCategories.
  ///
  /// In ar, this message translates to:
  /// **'اختر فئات المهارات'**
  String get selectCategories;

  /// No description provided for @attendanceCategory.
  ///
  /// In ar, this message translates to:
  /// **'الحضور'**
  String get attendanceCategory;

  /// No description provided for @categoryTotal.
  ///
  /// In ar, this message translates to:
  /// **'مجموع الفئة'**
  String get categoryTotal;

  /// No description provided for @lessonScores.
  ///
  /// In ar, this message translates to:
  /// **'تفصيل الدروس'**
  String get lessonScores;

  /// No description provided for @globalCategories.
  ///
  /// In ar, this message translates to:
  /// **'الفئات العامة'**
  String get globalCategories;

  /// No description provided for @waveOverrides.
  ///
  /// In ar, this message translates to:
  /// **'تخصيصات الموجة'**
  String get waveOverrides;

  /// No description provided for @effectiveCategories.
  ///
  /// In ar, this message translates to:
  /// **'الفئات الفعّالة'**
  String get effectiveCategories;

  /// No description provided for @waveOverride.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص الموجة'**
  String get waveOverride;

  /// No description provided for @maxScore.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة القصوى'**
  String get maxScore;

  /// No description provided for @weight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get weight;

  /// No description provided for @noCategoriesForLesson.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات مهارات مرتبطة بهذا الدرس'**
  String get noCategoriesForLesson;

  /// No description provided for @scoreCategory.
  ///
  /// In ar, this message translates to:
  /// **'فئة التقييم'**
  String get scoreCategory;

  /// No description provided for @landingBadge.
  ///
  /// In ar, this message translates to:
  /// **'تدريب التمثيل الصوتي والمسرح'**
  String get landingBadge;

  /// No description provided for @landingHeroTitle.
  ///
  /// In ar, this message translates to:
  /// **'تدرّب بذكاء. أدِّ بقوة.'**
  String get landingHeroTitle;

  /// No description provided for @landingHeroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مدرسة ديماس تجمع الدروس وحضور QR وتقييم المهارات ومتابعة التقدم في منصة واحدة للطلاب والمدربين.'**
  String get landingHeroSubtitle;

  /// No description provided for @landingPreviewLessons.
  ///
  /// In ar, this message translates to:
  /// **'مواد دروس غنية وجداول منظمة'**
  String get landingPreviewLessons;

  /// No description provided for @landingPreviewAttendance.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل فوري عبر QR مع قواعد التأخير'**
  String get landingPreviewAttendance;

  /// No description provided for @landingPreviewScores.
  ///
  /// In ar, this message translates to:
  /// **'تفصيل الحضور وفئات المهارات'**
  String get landingPreviewScores;

  /// No description provided for @landingStat1Value.
  ///
  /// In ar, this message translates to:
  /// **'100%'**
  String get landingStat1Value;

  /// No description provided for @landingStat1Label.
  ///
  /// In ar, this message translates to:
  /// **'متابعة رقمية للحضور'**
  String get landingStat1Label;

  /// No description provided for @landingStat2Value.
  ///
  /// In ar, this message translates to:
  /// **'عربي / EN'**
  String get landingStat2Value;

  /// No description provided for @landingStat2Label.
  ///
  /// In ar, this message translates to:
  /// **'تجربة تعلم ثنائية اللغة'**
  String get landingStat2Label;

  /// No description provided for @landingStat3Value.
  ///
  /// In ar, this message translates to:
  /// **'24/7'**
  String get landingStat3Value;

  /// No description provided for @landingStat3Label.
  ///
  /// In ar, this message translates to:
  /// **'وصول للدروس في أي وقت'**
  String get landingStat3Label;

  /// No description provided for @landingFeatures.
  ///
  /// In ar, this message translates to:
  /// **'مميزات المنصة'**
  String get landingFeatures;

  /// No description provided for @landingFeaturesSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل ما تحتاجه مدرستك المسرحية في مكان واحد'**
  String get landingFeaturesSubtitle;

  /// No description provided for @landingFeature1Title.
  ///
  /// In ar, this message translates to:
  /// **'موجات ومجموعات'**
  String get landingFeature1Title;

  /// No description provided for @landingFeature1Body.
  ///
  /// In ar, this message translates to:
  /// **'نظّم الطلاب في موجات ومستويات مع تقدم منظم.'**
  String get landingFeature1Body;

  /// No description provided for @landingFeature2Title.
  ///
  /// In ar, this message translates to:
  /// **'دروس تفاعلية'**
  String get landingFeature2Title;

  /// No description provided for @landingFeature2Body.
  ///
  /// In ar, this message translates to:
  /// **'فيديو وPDF واختبارات ومواد غنية لكل حصة.'**
  String get landingFeature2Body;

  /// No description provided for @landingFeature3Title.
  ///
  /// In ar, this message translates to:
  /// **'تقييم المهارات'**
  String get landingFeature3Title;

  /// No description provided for @landingFeature3Body.
  ///
  /// In ar, this message translates to:
  /// **'تابع الحركة ورد الفعل والإبداع والحضور لكل درس.'**
  String get landingFeature3Body;

  /// No description provided for @landingFeature4Title.
  ///
  /// In ar, this message translates to:
  /// **'إعلانات وتقارير'**
  String get landingFeature4Title;

  /// No description provided for @landingFeature4Body.
  ///
  /// In ar, this message translates to:
  /// **'أبقِ الطلاب على اطلاع وراقب الأداء بتقارير مباشرة.'**
  String get landingFeature4Body;

  /// No description provided for @landingHowItWorks.
  ///
  /// In ar, this message translates to:
  /// **'كيف تعمل المنصة'**
  String get landingHowItWorks;

  /// No description provided for @landingStep1.
  ///
  /// In ar, this message translates to:
  /// **'استلم رمز الدعوة وأنشئ حسابك'**
  String get landingStep1;

  /// No description provided for @landingStep2.
  ///
  /// In ar, this message translates to:
  /// **'سجّل في موجة واطلع على جدول دروسك'**
  String get landingStep2;

  /// No description provided for @landingStep3.
  ///
  /// In ar, this message translates to:
  /// **'احضر الحصة بمسح QR وأكمل مواد الدرس'**
  String get landingStep3;

  /// No description provided for @landingStep4.
  ///
  /// In ar, this message translates to:
  /// **'راجع درجاتك وتابع تقدمك عبر فئات المهارات'**
  String get landingStep4;

  /// No description provided for @landingCtaTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستعد للانضمام للموجة القادمة؟'**
  String get landingCtaTitle;

  /// No description provided for @landingCtaSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك برمز الدعوة وابدأ التعلم اليوم.'**
  String get landingCtaSubtitle;

  /// No description provided for @completeProfile.
  ///
  /// In ar, this message translates to:
  /// **'أكمل ملفك الشخصي'**
  String get completeProfile;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أخبرنا عن نفسك ليتعرف عليك فريق المدرسة ويعينك في الموجة المناسبة.'**
  String get completeProfileSubtitle;

  /// No description provided for @profilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة الملف الشخصي'**
  String get profilePhoto;

  /// No description provided for @age.
  ///
  /// In ar, this message translates to:
  /// **'العمر'**
  String get age;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @gender.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get gender;

  /// No description provided for @genderMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In ar, this message translates to:
  /// **'آخر'**
  String get genderOther;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In ar, this message translates to:
  /// **'أفضل عدم الإفصاح'**
  String get genderPreferNotToSay;

  /// No description provided for @selectGender.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار الجنس'**
  String get selectGender;

  /// No description provided for @invalidAge.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عمراً صحيحاً بين 5 و 120'**
  String get invalidAge;

  /// No description provided for @pendingUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون المعلقون'**
  String get pendingUsers;

  /// No description provided for @noPendingUsers.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في انتظار التعيين على موجة'**
  String get noPendingUsers;

  /// No description provided for @profileIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الملف الشخصي بعد'**
  String get profileIncomplete;

  /// No description provided for @assignWaveLevel.
  ///
  /// In ar, this message translates to:
  /// **'تعيين الموجة والمستوى'**
  String get assignWaveLevel;

  /// No description provided for @createUser.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createUser;

  /// No description provided for @createUserSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حساب طالب أو مسؤول. سيكمل الطلاب ملفهم الشخصي بعد أول تسجيل دخول.'**
  String get createUserSubtitle;

  /// No description provided for @accountType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get accountType;

  /// No description provided for @studentAccount.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get studentAccount;

  /// No description provided for @adminAccount.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get adminAccount;

  /// No description provided for @pendingAssignmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار موجتك'**
  String get pendingAssignmentTitle;

  /// No description provided for @pendingAssignmentBody.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ ملفك الشخصي. سيقوم المسؤول بتعيينك في موجة ومستوى قريباً. ستتمكن من الوصول للدروس بعد التعيين.'**
  String get pendingAssignmentBody;

  /// No description provided for @userDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المستخدم'**
  String get userDetails;

  /// No description provided for @profileComplete.
  ///
  /// In ar, this message translates to:
  /// **'الملف مكتمل'**
  String get profileComplete;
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
