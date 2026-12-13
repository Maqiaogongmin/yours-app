/// Subjective post-workout mood. Stored in Drift and Yours Vault by stable [key].
enum WorkoutMood {
  great('great'),
  good('good'),
  meh('meh'),
  tired('tired'),
  sore('sore');

  const WorkoutMood(this.key);

  final String key;

  static WorkoutMood? fromKey(String? key) {
    if (key == null || key.isEmpty) {
      return null;
    }
    for (final mood in values) {
      if (mood.key == key) {
        return mood;
      }
    }
    return null;
  }

  String get asset => 'assets/mood/$key.png';
}
