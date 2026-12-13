library;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:yours/redesign/data/local_training_models.dart';

const profileVolumeRangePrefKey = 'profile.volumeRange';

Future<VolumeRange> loadProfileVolumeRange() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(profileVolumeRangePrefKey);
    return VolumeRange.values.asNameMap()[name] ?? VolumeRange.week;
  } on Object {
    return VolumeRange.week;
  }
}

Future<void> saveProfileVolumeRange(VolumeRange range) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(profileVolumeRangePrefKey, range.name);
  } on Object {
    // UI preference failure should not interrupt range switching.
  }
}
