class SettingsModel {
  final bool useIndianFormat;

  SettingsModel({this.useIndianFormat = true});

  SettingsModel copyWith({bool? useIndianFormat}) {
    return SettingsModel(
      useIndianFormat: useIndianFormat ?? this.useIndianFormat,
    );
  }
}
