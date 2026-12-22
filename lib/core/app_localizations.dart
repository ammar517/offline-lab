import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  static const List<Locale> supportedLocales = [
    Locale('tr'),
    Locale('en'),
  ];

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizations.delegate,
  ];

  final Locale locale;
  Map<String, dynamic>? _localizedStrings;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/core/l10n/${locale.languageCode}.json',
      );
      _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
      return true;
    } catch (e) {
      // Fallback to English if locale file not found
      if (locale.languageCode != 'en') {
        try {
          final String jsonString = await rootBundle.loadString(
            'lib/core/l10n/en.json',
          );
          _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
          return true;
        } catch (e) {
          return false;
        }
      }
      return false;
    }
  }

  String translate(String key) {
    if (_localizedStrings == null) return key;
    return _localizedStrings![key] ?? key;
  }

  // Convenience getters for common translations
  String get appName => translate('app_name');
  String get appSubtitle => translate('app_subtitle');
  String get navDashboard => translate('nav_dashboard');
  String get navProjects => translate('nav_projects');
  String get navTasks => translate('nav_tasks');
  String get navBuild => translate('nav_build');
  String get navSettings => translate('nav_settings');
  String get buttonSave => translate('button_save');
  String get buttonCancel => translate('button_cancel');
  String get buttonDelete => translate('button_delete');
  String get buttonConfirm => translate('button_confirm');
  String get loading => translate('loading');
  String get errorGeneric => translate('error_generic');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['tr', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}