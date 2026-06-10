// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مدرسة ديماس للمسرح';

  @override
  String get home => 'الرئيسية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLessons => 'الدروس';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navScores => 'الدرجات';

  @override
  String get navProfile => 'الملف';

  @override
  String get lessons => 'الدروس';

  @override
  String get calendar => 'جدول الدروس';

  @override
  String get scores => 'الدرجات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get invitationCode => 'رمز الدعوة';

  @override
  String get onboardingTitle1 => 'من السهل تحقيق أهدافك';

  @override
  String get onboardingSubtitle1 => 'مع تطبيق التعلم هذا';

  @override
  String get skip => 'تخطي';

  @override
  String get nextQuestion => 'التالي';

  @override
  String get startNewGoal => 'ابدأ هدفاً جديداً';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get dailyTasks => 'المهام اليومية';

  @override
  String get search => 'بحث';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get startLesson => 'ابدأ الدرس';

  @override
  String get lessonLocked => 'الدرس مقفل';

  @override
  String unlocksAt(String date) {
    return 'يُفتح في $date';
  }

  @override
  String get courseSkills => 'مهارات الدرس';

  @override
  String get courseTeacher => 'مدرس الدرس';

  @override
  String duration(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String hours(int hours) {
    return '$hours ساعة';
  }

  @override
  String get rating => 'التقييم';

  @override
  String get myScores => 'درجاتي';

  @override
  String get attendancePoints => 'نقاط الحضور';

  @override
  String get gradeScore => 'الدرجات';

  @override
  String get overallScore => 'المجموع';

  @override
  String get myQrCode => 'رمز QR الخاص بي';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get awaitingAssignmentTitle => 'في انتظار التعيين';

  @override
  String get awaitingAssignmentBody =>
      'تم إنشاء حسابك بنجاح. سيتم تعيينك في موجة ومستوى من قبل الإدارة قريباً.';

  @override
  String get announcements => 'الإعلانات';

  @override
  String get noLessons => 'لا توجد دروس';

  @override
  String get noTasks => 'لا توجد مهام اليوم';

  @override
  String get noAnnouncements => 'لا توجد إعلانات';

  @override
  String get noScores => 'لا توجد درجات بعد';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get errorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get error => 'خطأ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get openLink => 'فتح الرابط';

  @override
  String get scanQrHint => 'اعرض هذا الرمز للمدرس عند الحضور';

  @override
  String get scanQrWebHint =>
      'اسمح بالوصول للكاميرا لمسح رمز الطالب، أو الصق الرمز من ملف الطالب أدناه.';

  @override
  String get scanQr => 'مسح QR';

  @override
  String get wave => 'الموجة';

  @override
  String get description => 'الوصف';

  @override
  String get locked => 'مقفل';

  @override
  String get unlocked => 'متاح';

  @override
  String get invalidInvitation => 'رمز الدعوة غير صالح';

  @override
  String get invalidCredentials => 'بيانات الدخول غير صحيحة';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get adminDashboard => 'لوحة الإدارة';

  @override
  String get waves => 'الموجات';

  @override
  String get levels => 'المستويات';

  @override
  String get users => 'المستخدمون';

  @override
  String get invitations => 'الدعوات';

  @override
  String get grades => 'الدرجات';

  @override
  String get reports => 'التقارير';

  @override
  String get attendance => 'الحضور';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get add => 'إضافة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get createWave => 'إنشاء موجة';

  @override
  String get createLevel => 'إنشاء مستوى';

  @override
  String get createLesson => 'إنشاء درس';

  @override
  String get createInvitation => 'إنشاء دعوة';

  @override
  String get level => 'المستوى';

  @override
  String get lesson => 'الدرس';

  @override
  String get minutes => 'الدقائق';

  @override
  String get manualUnlock => 'فتح يدوي';

  @override
  String get assignLevel => 'تعيين المستوى';

  @override
  String get enrollUser => 'تسجيل المستخدم';

  @override
  String get filter => 'تصفية';

  @override
  String get export => 'تصدير';

  @override
  String get quiz => 'اختبار';

  @override
  String get test => 'اختبار';

  @override
  String get addQuestion => 'إضافة سؤال';

  @override
  String get addOption => 'إضافة خيار';

  @override
  String get correct => 'صحيح';

  @override
  String get timeRemaining => 'الوقت المتبقي';

  @override
  String get success => 'تم بنجاح';

  @override
  String get onTime => 'في الوقت';

  @override
  String get late => 'متأخر';

  @override
  String get attendedNoCredit => 'حاضر بدون نقاط';

  @override
  String get user => 'المستخدم';

  @override
  String get grade => 'الدرجة';

  @override
  String get attendanceRecorded => 'تم تسجيل الحضور';

  @override
  String get alreadyRecorded => 'تم التسجيل مسبقاً';

  @override
  String get invalidQr => 'رمز QR غير صالح';

  @override
  String get enterQrManually => 'إدخال الرمز يدوياً';

  @override
  String get selectLesson => 'اختر الدرس';

  @override
  String get materials => 'المواد';

  @override
  String get priority => 'الأولوية';

  @override
  String get publishedAt => 'تاريخ النشر';

  @override
  String get globalAnnouncement => 'إعلان عام';

  @override
  String get active => 'نشط';

  @override
  String get draft => 'مسودة';

  @override
  String get archived => 'مؤرشف';

  @override
  String get totalUsers => 'إجمالي المستخدمين';

  @override
  String get totalWaves => 'إجمالي الموجات';

  @override
  String get attendanceRate => 'نسبة الحضور';

  @override
  String get scoreCategories => 'فئات التقييم';

  @override
  String get enterScores => 'إدخال الدرجات';

  @override
  String get gradingEnabled => 'تفعيل تقييم المهارات';

  @override
  String get gradingEnabledHint => 'عند الإيقاف، يُحتسب الحضور فقط لهذا الدرس';

  @override
  String get selectCategories => 'اختر فئات المهارات';

  @override
  String get attendanceCategory => 'الحضور';

  @override
  String get categoryTotal => 'مجموع الفئة';

  @override
  String get lessonScores => 'تفصيل الدروس';

  @override
  String get globalCategories => 'الفئات العامة';

  @override
  String get waveOverrides => 'تخصيصات الموجة';

  @override
  String get effectiveCategories => 'الفئات الفعّالة';

  @override
  String get waveOverride => 'تخصيص الموجة';

  @override
  String get maxScore => 'الدرجة القصوى';

  @override
  String get weight => 'الوزن';

  @override
  String get noCategoriesForLesson => 'لا توجد فئات مهارات مرتبطة بهذا الدرس';

  @override
  String get scoreCategory => 'فئة التقييم';

  @override
  String get landingBadge => 'تدريب التمثيل الصوتي والمسرح';

  @override
  String get landingHeroTitle => 'تدرّب بذكاء. أدِّ بقوة.';

  @override
  String get landingHeroSubtitle =>
      'مدرسة ديماس تجمع الدروس وحضور QR وتقييم المهارات ومتابعة التقدم في منصة واحدة للطلاب والمدربين.';

  @override
  String get landingPreviewLessons => 'مواد دروس غنية وجداول منظمة';

  @override
  String get landingPreviewAttendance => 'تسجيل فوري عبر QR مع قواعد التأخير';

  @override
  String get landingPreviewScores => 'تفصيل الحضور وفئات المهارات';

  @override
  String get landingStat1Value => '100%';

  @override
  String get landingStat1Label => 'متابعة رقمية للحضور';

  @override
  String get landingStat2Value => 'عربي / EN';

  @override
  String get landingStat2Label => 'تجربة تعلم ثنائية اللغة';

  @override
  String get landingStat3Value => '24/7';

  @override
  String get landingStat3Label => 'وصول للدروس في أي وقت';

  @override
  String get landingFeatures => 'مميزات المنصة';

  @override
  String get landingFeaturesSubtitle =>
      'كل ما تحتاجه مدرستك المسرحية في مكان واحد';

  @override
  String get landingFeature1Title => 'موجات ومجموعات';

  @override
  String get landingFeature1Body =>
      'نظّم الطلاب في موجات ومستويات مع تقدم منظم.';

  @override
  String get landingFeature2Title => 'دروس تفاعلية';

  @override
  String get landingFeature2Body => 'فيديو وPDF واختبارات ومواد غنية لكل حصة.';

  @override
  String get landingFeature3Title => 'تقييم المهارات';

  @override
  String get landingFeature3Body =>
      'تابع الحركة ورد الفعل والإبداع والحضور لكل درس.';

  @override
  String get landingFeature4Title => 'إعلانات وتقارير';

  @override
  String get landingFeature4Body =>
      'أبقِ الطلاب على اطلاع وراقب الأداء بتقارير مباشرة.';

  @override
  String get landingHowItWorks => 'كيف تعمل المنصة';

  @override
  String get landingStep1 => 'استلم رمز الدعوة وأنشئ حسابك';

  @override
  String get landingStep2 => 'سجّل في موجة واطلع على جدول دروسك';

  @override
  String get landingStep3 => 'احضر الحصة بمسح QR وأكمل مواد الدرس';

  @override
  String get landingStep4 => 'راجع درجاتك وتابع تقدمك عبر فئات المهارات';

  @override
  String get landingCtaTitle => 'مستعد للانضمام للموجة القادمة؟';

  @override
  String get landingCtaSubtitle => 'أنشئ حسابك برمز الدعوة وابدأ التعلم اليوم.';

  @override
  String get completeProfile => 'أكمل ملفك الشخصي';

  @override
  String get completeProfileSubtitle =>
      'أخبرنا عن نفسك ليتعرف عليك فريق المدرسة ويعينك في الموجة المناسبة.';

  @override
  String get profilePhoto => 'صورة الملف الشخصي';

  @override
  String get age => 'العمر';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get gender => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderOther => 'آخر';

  @override
  String get genderPreferNotToSay => 'أفضل عدم الإفصاح';

  @override
  String get selectGender => 'يرجى اختيار الجنس';

  @override
  String get invalidAge => 'أدخل عمراً صحيحاً بين 5 و 120';

  @override
  String get pendingUsers => 'المستخدمون المعلقون';

  @override
  String get noPendingUsers => 'لا يوجد طلاب في انتظار التعيين على موجة';

  @override
  String get profileIncomplete => 'لم يكتمل الملف الشخصي بعد';

  @override
  String get assignWaveLevel => 'تعيين الموجة والمستوى';

  @override
  String get createUser => 'إنشاء حساب';

  @override
  String get createUserSubtitle =>
      'أنشئ حساب طالب أو مسؤول. سيكمل الطلاب ملفهم الشخصي بعد أول تسجيل دخول.';

  @override
  String get accountType => 'نوع الحساب';

  @override
  String get studentAccount => 'طالب';

  @override
  String get adminAccount => 'مسؤول';

  @override
  String get pendingAssignmentTitle => 'في انتظار موجتك';

  @override
  String get pendingAssignmentBody =>
      'تم حفظ ملفك الشخصي. سيقوم المسؤول بتعيينك في موجة ومستوى قريباً. ستتمكن من الوصول للدروس بعد التعيين.';

  @override
  String get userDetails => 'تفاصيل المستخدم';

  @override
  String get profileComplete => 'الملف مكتمل';
}
