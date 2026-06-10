import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';

class GenderHelper {
  GenderHelper._();

  static String label(AppLocalizations l10n, Gender gender) => switch (gender) {
        Gender.male => l10n.genderMale,
        Gender.female => l10n.genderFemale,
        Gender.other => l10n.genderOther,
        Gender.preferNotToSay => l10n.genderPreferNotToSay,
      };
}
