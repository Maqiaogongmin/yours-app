part of '../local_training_repository.dart';

class _LocalTrainingStatsReader {
  _LocalTrainingStatsReader(this.database);

  final LocalTrainingDatabase database;

  Future<LocalTrainingStats> getStats({
    required DateTime from,
    required DateTime to,
  }) async {
    final sessions = await (database.select(
      database.localWorkoutSessions,
    )..where((session) => session.startedAt.isBetweenValues(from, to))).get();
    final logs = await (database.select(
      database.localWorkoutLogs,
    )..where((log) => log.createdAt.isBetweenValues(from, to))).get();

    final standardLogs = logs
        .where((log) => normalizeLocalRecordMode(log.recordMode) != localRecordModeFree)
        .toList();
    final volume = standardLogs.fold<num>(0, (sum, log) => sum + _logVolume(log));
    final duration = sessions.fold<Duration>(Duration.zero, (sum, session) {
      final ended = session.endedAt;
      if (ended == null) {
        return sum;
      }
      return sum + ended.difference(session.startedAt);
    });

    return LocalTrainingStats(
      sessionCount: sessions.length,
      setCount: standardLogs.length,
      totalVolume: volume,
      duration: duration,
      freeRecordCount: logs.length - standardLogs.length,
    );
  }

  Future<Map<DateTime, LocalTrainingDailyRecord>> getDailyRecordsForMonth(
    DateTime month,
  ) async {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final sessions =
        await (database.select(database.localWorkoutSessions)
              ..where((session) => session.startedAt.isBetweenValues(from, to))
              ..orderBy([(session) => OrderingTerm.asc(session.startedAt)]))
            .get();

    final logsBySessionId = _groupWorkoutLogsBySession(
      await _loadWorkoutLogsForSessionIds(
        database,
        sessions.map((session) => session.id),
      ),
    );
    final missingDayIds = <int>{
      for (final session in sessions)
        if (session.dayNameSnapshot.trim().isEmpty && session.dayId != null) session.dayId!,
    }.toList();
    final dayNamesById = missingDayIds.isEmpty
        ? const <int, String>{}
        : {
            for (final day in await (database.select(
              database.localTrainingDays,
            )..where((row) => row.id.isIn(missingDayIds))).get())
              day.id: day.name.trim(),
          };

    final records = <DateTime, _DailyRecordAccumulator>{};
    for (final session in sessions) {
      final logs = logsBySessionId[session.id] ?? <LocalWorkoutLog>[];
      if (logs.isEmpty && session.endedAt != null) {
        continue;
      }
      final dayKey = DateTime(
        session.startedAt.year,
        session.startedAt.month,
        session.startedAt.day,
      );
      final accumulator = records.putIfAbsent(
        dayKey,
        () => _DailyRecordAccumulator(dayKey),
      );
      accumulator.sessionCount += 1;
      final standardLogs = logs
          .where((log) => normalizeLocalRecordMode(log.recordMode) != localRecordModeFree)
          .toList();
      accumulator.setCount += standardLogs.length;
      accumulator.freeRecordCount += logs.length - standardLogs.length;
      accumulator.totalVolume += standardLogs.fold<num>(
        0,
        (sum, log) => sum + _logVolume(log),
      );
      final ended = session.endedAt;
      if (ended != null) {
        accumulator.duration += ended.difference(session.startedAt);
      }
      final mood = WorkoutMood.fromKey(session.mood);
      if (mood != null) {
        accumulator.mood = mood;
      }
      final snapshotDayName = session.dayNameSnapshot.trim();
      final dayName = snapshotDayName.isNotEmpty
          ? snapshotDayName
          : (session.dayId == null ? '' : (dayNamesById[session.dayId!] ?? ''));
      if (dayName.isNotEmpty && !accumulator.dayNames.contains(dayName)) {
        accumulator.dayNames.add(dayName);
      }
      final note = session.note.trim();
      if (note.isNotEmpty) {
        accumulator.notes.add(note);
      }
      final cleanNote = _userNoteOf(note);
      if (cleanNote.isNotEmpty) {
        accumulator.userNotes.add(cleanNote);
      }
      if (note.contains('未完成训练计划')) {
        accumulator.incomplete = true;
      }
    }

    return records.map((date, record) => MapEntry(date, record.toRecord()));
  }

  Future<ProfileSummary> getProfileSummary(
    DateTime now, {
    required int firstWeekday,
  }) async {
    final s = database.localWorkoutSessions;
    final l = database.localWorkoutLogs;

    final hasLog = existsQuery(
      database.select(l)..where((x) => x.sessionId.equalsExp(s.id)),
    );
    final starts = await (database.selectOnly(s)
          ..addColumns([s.startedAt])
          ..where(hasLog))
        .map((row) => row.read(s.startedAt)!)
        .get();
    final days = <DateTime>{
      for (final t in starts) DateTime(t.year, t.month, t.day),
    };
    final firstDay = days.isEmpty
        ? null
        : days.reduce((a, b) => a.isBefore(b) ? a : b);

    final starts4 = <VolumeRange, DateTime>{
      for (final r in VolumeRange.values)
        r: volumeRangeStart(r, now, firstWeekday: firstWeekday),
    };
    final from = starts4.values.reduce((a, b) => a.isBefore(b) ? a : b);
    final rows = await (database.select(l).join([
          innerJoin(s, s.id.equalsExp(l.sessionId)),
        ])..where(s.startedAt.isBiggerOrEqualValue(from)))
        .get();

    final volume = <VolumeRange, num>{for (final r in VolumeRange.values) r: 0};
    for (final row in rows) {
      final log = row.readTable(l);
      if (normalizeLocalRecordMode(log.recordMode) == localRecordModeFree) {
        continue;
      }
      final started = row.readTable(s).startedAt;
      final v = _logVolume(log);
      for (final r in VolumeRange.values) {
        if (!started.isBefore(starts4[r]!)) {
          volume[r] = volume[r]! + v;
        }
      }
    }

    return ProfileSummary(
      companionDays: days.length,
      firstDay: firstDay,
      volume: volume,
    );
  }

  /// Most recent workout session mood recorded on or before [now]'s calendar day.
  Future<WorkoutMood?> latestMood(DateTime now) async {
    final s = database.localWorkoutSessions;
    final end = DateTime(now.year, now.month, now.day + 1);
    final rows = await (database.select(s)
          ..where(
            (x) =>
                x.mood.isNotNull() &
                x.mood.equals('').not() &
                x.startedAt.isSmallerThanValue(end),
          )
          ..orderBy([(x) => OrderingTerm.desc(x.startedAt)])
          ..limit(8))
        .get();
    for (final row in rows) {
      final parsed = WorkoutMood.fromKey(row.mood);
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  String _userNoteOf(String rawNote) {
    final cleanedLines = <String>[];
    for (final line in rawNote.split('\n')) {
      var trimmed = line.trim();
      if (trimmed.isEmpty || trimmed == '未完成训练计划') {
        continue;
      }
      if (trimmed.startsWith('未完成训练计划：') || trimmed.startsWith('未完成训练计划:')) {
        trimmed = trimmed.substring('未完成训练计划：'.length).trim();
      }
      if (trimmed.isNotEmpty) {
        cleanedLines.add(trimmed);
      }
    }
    return cleanedLines.join(' · ');
  }
}

class _DailyRecordAccumulator {
  final DateTime date;
  var sessionCount = 0;
  var setCount = 0;
  num totalVolume = 0;
  var duration = Duration.zero;
  var incomplete = false;
  var freeRecordCount = 0;
  WorkoutMood? mood;
  final dayNames = <String>[];
  final notes = <String>[];
  final userNotes = <String>[];

  _DailyRecordAccumulator(this.date);

  LocalTrainingDailyRecord toRecord() {
    return LocalTrainingDailyRecord(
      date: date,
      name: incomplete ? '未完成训练' : '训练记录',
      sessionCount: sessionCount,
      setCount: setCount,
      totalVolume: totalVolume,
      duration: duration,
      freeRecordCount: freeRecordCount,
      note: notes.isEmpty ? '当天训练已保存到本地数据库。' : notes.join('\n'),
      incomplete: incomplete,
      mood: mood,
      dayNames: List.unmodifiable(dayNames),
      userNote: userNotes.join(' · '),
    );
  }
}
