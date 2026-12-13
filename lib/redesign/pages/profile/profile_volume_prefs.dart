library;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/redesign/data/local_training_models.dart';

const profileVolumeRangePrefKey = 'profile.volumeRange';

Future<VolumeRange> loadProfileVolumeRange({
  SharedPreferencesAsync? preferences,
}) async {
  try {
    final prefs = preferences ?? SharedPreferencesAsync();
    final name = await prefs.getString(profileVolumeRangePrefKey);
    return VolumeRange.values.asNameMap()[name] ?? VolumeRange.week;
  } on Object {
    return VolumeRange.week;
  }
}

Future<void> saveProfileVolumeRange(
  VolumeRange range, {
  SharedPreferencesAsync? preferences,
}) async {
  try {
    final prefs = preferences ?? SharedPreferencesAsync();
    await prefs.setString(profileVolumeRangePrefKey, range.name);
  } on Object {
    // UI preference failure should not interrupt range switching.
  }
}
