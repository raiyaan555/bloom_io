import 'package:flutter/material.dart';
import '../models/settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsModel _settings = SettingsModel();

  bool get useIndianFormat => _settings.useIndianFormat;

  void toggleNumberFormat() {
    _settings = _settings.copyWith(useIndianFormat: !_settings.useIndianFormat);
    notifyListeners();
  }
}
