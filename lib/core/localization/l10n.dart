import 'package:flutter/widgets.dart';
import 'package:tech_task/generated/l10n/app_localizations.dart';

/// Extension to easily access AppLocalizations from BuildContext
extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Supported locales for the application
class AppLocales {
  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('es', ''), // Spanish
  ];

  static const Locale fallbackLocale = Locale('en', '');
}
