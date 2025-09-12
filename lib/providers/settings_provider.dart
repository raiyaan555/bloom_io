import 'package:flutter/material.dart';
import '../models/settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsModel _settings = SettingsModel();

  bool get useIndianFormat => _settings.useIndianFormat;
  bool get isPremium => _settings.isPremium; // ✅ premium flag

  void toggleNumberFormat() {
    _settings = _settings.copyWith(
      useIndianFormat: !_settings.useIndianFormat,
    );
    notifyListeners();
  }

  /// ✅ Call this when user purchases "Remove Ads"
  void setPremium(bool value) {
    _settings = _settings.copyWith(isPremium: value);
    notifyListeners();
  }
}
