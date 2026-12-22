import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService extends ChangeNotifier {
  static const String _prefsKey = 'app_language_code';
  static const Locale _defaultLocale = Locale('tr');

  Locale _currentLocale = _defaultLocale;
  Map<String, dynamic>? _localizedStrings;
  bool _isLoading = false;

  Locale get currentLocale => _currentLocale;
  Locale get locale => _currentLocale;
  bool get isLoading => _isLoading;
  bool get isTurkish => _currentLocale.languageCode == 'tr';
  bool get isEnglish => _currentLocale.languageCode == 'en';

  LocalizationService() {
    _loadSavedLocale();
  }

  Future<void> loadPreference() async {
    await _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? langCode = prefs.getString(_prefsKey);
      if (langCode != null && ['tr', 'en'].contains(langCode)) {
        _currentLocale = Locale(langCode);
        await _loadTranslations();
        notifyListeners();
      }
    } catch (e) {
      // Use default locale if loading fails
      await _loadTranslations();
    }
  }

  Future<void> _loadTranslations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String jsonString = await rootBundle.loadString(
        'lib/core/l10n/${_currentLocale.languageCode}.json',
      );
      _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      // Fallback to English
      try {
        final String jsonString = await rootBundle.loadString(
          'lib/core/l10n/en.json',
        );
        _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
      } catch (e) {
        _localizedStrings = {};
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!['tr', 'en'].contains(locale.languageCode)) return;
    if (_currentLocale == locale) return;

    _currentLocale = locale;
    notifyListeners();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, locale.languageCode);
    } catch (e) {
      // Ignore save errors
    }

    await _loadTranslations();
  }

  Future<void> setLanguage(String languageCode) async {
    await setLocale(Locale(languageCode));
  }

  String translate(String key) {
    if (_localizedStrings == null) return key;
    return _localizedStrings![key] ?? key;
  }

  // Convenience getters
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