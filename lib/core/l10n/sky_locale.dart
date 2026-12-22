import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User-facing language preference stored in Drift `AppPreferences`.
enum SkyLocalePreference {
  system,
  ko,
  en;

  String? get storageCode => switch (this) {
    SkyLocalePreference.system => null,
    SkyLocalePreference.ko => 'ko',
    SkyLocalePreference.en => 'en',
  };

  static SkyLocalePreference fromStorageCode(String? code) {
    return switch (code?.trim().toLowerCase()) {
      'ko' => SkyLocalePreference.ko,
      'en' => SkyLocalePreference.en,
      _ => SkyLocalePreference.system,
    };
  }
}

/// Active resolved language rendered across the entire app.
enum SkyLanguage {
  en,
  ko;

  bool get isKorean => this == SkyLanguage.ko;
  String get code => name;
}

class SkyLocaleController extends Notifier<SkyLocalePreference> {
  @override
  SkyLocalePreference build() => SkyLocalePreference.system;

  void setPreference(SkyLocalePreference preference) {
    state = preference;
  }
}

final skyLocalePreferenceProvider =
    NotifierProvider<SkyLocaleController, SkyLocalePreference>(
      SkyLocaleController.new,
    );

/// Resolves the active language from user override or platform locale.
final skyLanguageProvider = Provider<SkyLanguage>((ref) {
  final pref = ref.watch(skyLocalePreferenceProvider);
  return switch (pref) {
    SkyLocalePreference.ko => SkyLanguage.ko,
    SkyLocalePreference.en => SkyLanguage.en,
    SkyLocalePreference.system =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode
                  .toLowerCase() ==
              'ko'
          ? SkyLanguage.ko
          : SkyLanguage.en,
  };
});
