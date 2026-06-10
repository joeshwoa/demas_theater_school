import 'package:flutter/material.dart';

class LocaleHelper {
  LocaleHelper._();

  static String localizedField({
    required BuildContext context,
    required String ar,
    required String en,
  }) {
    final code = Localizations.localeOf(context).languageCode;
    return code == 'ar' ? ar : en;
  }

  static String localizedFieldFromLocale({
    required Locale locale,
    required String ar,
    required String en,
  }) {
    return locale.languageCode == 'ar' ? ar : en;
  }

  static bool isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';
}
