/// Stable Hive [TypeAdapter.typeId] values — do not renumber after release.
enum HiveObjectType {
  habbit(0),

  /// Reserved for app settings (e.g. tab index). Add [SettingsAdapter] when ready.
  settings(1),

  habbitLog(2);

  const HiveObjectType(this.typeId);

  final int typeId;
}
