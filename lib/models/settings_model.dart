class SettingsModel {
  final bool useIndianFormat;
  final bool isPremium;

  SettingsModel({
    this.useIndianFormat = true,
    this.isPremium = false,
  });

  SettingsModel copyWith({
    bool? useIndianFormat,
    bool? isPremium,
  }) {
    return SettingsModel(
      useIndianFormat: useIndianFormat ?? this.useIndianFormat,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}
