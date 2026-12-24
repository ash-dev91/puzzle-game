import 'package:brain_crown/language.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter's own words, spelled like the rest of the game.
class BritishWords extends DefaultMaterialLocalizations {
  const new();

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _BritishWordsDelegate();

  @override
  String get licensesPageTitle => 'Licences';

  @override
  String get viewLicensesButtonLabel => 'View licences';

  @override
  String licensesPackageDetailText(int licenseCount) => switch (licenseCount) {
    0 => 'No licences.',
    1 => '1 licence.',
    _ => '$licenseCount licences.',
  };
}

class _BritishWordsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const new();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == Language.english.code;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const BritishWords());

  @override
  bool shouldReload(_BritishWordsDelegate old) => false;
}
