/// Exercise library page — local-first custom exercise library.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/app_database.dart';
import 'package:yours/redesign/data/custom_exercise_database.dart';
import 'package:yours/redesign/data/custom_exercise_models.dart';
import 'package:yours/redesign/data/custom_exercise_repository.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/built_in_exercise_localizations.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

part 'exercise_library_cards.dart';
part 'exercise_library_detail.dart';
part 'exercise_library_editor.dart';

const List<String> kExerciseBodyPartPresets = [
  '胸',
  '背',
  '腿',
  '肩',
  '手臂',
  '核心',
  '全身',
];

const List<String> kExerciseEquipmentPresets = [
  '杠铃',
  '哑铃',
  '绳索',
  '器械',
  '自重',
  '壶铃',
];

String _exerciseDisplayTitle(BuildContext context, CustomExerciseModel exercise) {
  return localizedBuiltInExercise(context, exercise)?.name ?? exercise.displayName;
}

String _exerciseCategoryText(BuildContext context, CustomExerciseModel exercise) {
  final builtIn = localizedBuiltInExercise(context, exercise);
  final partRaw = exercise.bodyPart.trim();
  final equipRaw = exercise.equipment.trim();
  final parts = <String>[
    if (partRaw.isNotEmpty) builtIn?.bodyPart ?? localizedExerciseCategory(context, partRaw),
    if (equipRaw.isNotEmpty)
      builtIn?.equipment ?? localizedExerciseCategory(context, equipRaw),
  ];
  return parts.where((s) => s.trim().isNotEmpty).join(' · ');
}

String _exerciseSummaryText(BuildContext context, CustomExerciseModel exercise) {
  final builtIn = localizedBuiltInExercise(context, exercise);
  if (builtIn != null && builtIn.description.trim().isNotEmpty) {
    return builtIn.description.trim();
  }
  final description = exercise.description.trim();
  if (description.isNotEmpty) {
    return description;
  }
  return exercise.primaryMuscles.trim();
}

class ExerciseLibraryPage extends StatefulWidget {
  const ExerciseLibraryPage({super.key, this.repository});

  final CustomExerciseRepository? repository;

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage> {
  late final CustomExerciseRepository _repository;
  late Future<void> _initFuture;
  final _searchController = TextEditingController();
  final Map<int, GlobalKey> _rowKeys = <int, GlobalKey>{};
  final Set<int> _deletingIds = <int>{};
  String? _expandedPart;
  int? _highlightExerciseId;
  Timer? _highlightTimer;
  Timer? _scrollTimer;
  var _exercises = <CustomExerciseModel>[];

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ?? CustomExerciseRepository(locator<CustomExerciseDatabase>());
    _initFuture = _loadExercises();
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _scrollTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    await _repository.ensureSeedData();
    _exercises = await _repository.listExercises();
  }

  Future<void> _handleSaved(CustomExerciseModel saved) async {
    final savedId = await _repository.saveExercise(saved);
    if (!mounted) {
      return;
    }
    final list = await _repository.listExercises();
    if (!mounted) {
      return;
    }
    _highlightTimer?.cancel();
    _scrollTimer?.cancel();
    _searchController.clear();
    setState(() {
      _exercises = list;
      _expandedPart = saved.bodyPart.trim();
      _highlightExerciseId = savedId;
    });

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _highlightTimer = Timer(
      disableAnimations ? Duration.zero : const Duration(milliseconds: 1400),
      () {
        if (mounted) {
          setState(() => _highlightExerciseId = null);
        }
      },
    );
    _scrollTimer = Timer(
      disableAnimations ? Duration.zero : const Duration(milliseconds: 380),
      () {
        if (!mounted) {
          return;
        }
        final rowContext = _rowKeys[savedId]?.currentContext;
        if (rowContext != null) {
          Scrollable.ensureVisible(
            rowContext,
            alignment: 0.5,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );
  }

  Future<void> _handleDelete(CustomExerciseModel exercise) async {
    final id = exercise.id;
    if (id != null && !MediaQuery.disableAnimationsOf(context)) {
      setState(() => _deletingIds.add(id));
      await Future<void>.delayed(const Duration(milliseconds: 320));
      if (!mounted) {
        return;
      }
    }
    await _repository.deleteExercise(exercise);
    if (!mounted) {
      return;
    }
    final list = await _repository.listExercises();
    if (!mounted) {
      return;
    }
    setState(() {
      if (id != null) {
        _deletingIds.remove(id);
      }
      _exercises = list;
    });
  }

  Future<void> _openExerciseSheet({
    CustomExerciseModel? exercise,
    String? initialName,
  }) async {
    await showYoursMorphSheet<void>(
      context,
      builder: (_) => _ExerciseSheet(
        exercise: exercise,
        initialName: initialName,
        onSave: _handleSaved,
        onDelete: _handleDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: CircularProgressIndicator(color: palette.accent),
          );
        }

        final query = _searchController.text.trim();
        final isSearching = query.isNotEmpty;
        final groups = groupExercisesByPart(
          _exercises,
          query,
          localizeCategory: (cat) => localizedExerciseCategory(context, cat),
          localizeName: (ex) => localizedBuiltInExercise(context, ex)?.name ?? '',
          localizeDescription: (ex) =>
              localizedBuiltInExercise(context, ex)?.description ?? '',
        );
        final exactMatch = hasExactExerciseNameMatch(
          _exercises,
          query,
          localizeName: (ex) => localizedBuiltInExercise(context, ex)?.name ?? '',
        );
        final showQuickCreate = isSearching && !exactMatch;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            kGutter,
            12,
            kGutter,
            YoursFloatingTabBar.contentBottomPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YoursPageHeader(
                title: context.l10n.exerciseLibrary,
                trailing: IconButton(
                  key: const ValueKey('exercise-add'),
                  tooltip: context.l10n.exerciseAdd,
                  onPressed: () => _openExerciseSheet(),
                  icon: Icon(Icons.add_rounded, color: palette.fg, size: 26),
                ),
              ),
              YoursSearchField(
                key: const ValueKey('exercise-search'),
                controller: _searchController,
                hintText: context.l10n.exerciseSearchOrCreateHint,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 14),
              if (groups.isEmpty && !showQuickCreate)
                YoursEmptyState(
                  key: const ValueKey('exercise-empty-state'),
                  message: context.l10n.exerciseEmpty,
                  icon: Icons.format_list_bulleted_outlined,
                  actionLabel: context.l10n.commonAdd,
                  onAction: () => _openExerciseSheet(),
                )
              else
                YoursSurfaceCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      context.yoursRadius(YoursRadiusRole.card),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < groups.length; i++) ...[
                          _PartSection(
                            group: groups[i],
                            expanded: isSearching || _expandedPart == groups[i].partKey,
                            searchQuery: query,
                            highlightId: _highlightExerciseId,
                            deletingIds: _deletingIds,
                            rowKeyFor: (ex) => ex.id == null
                                ? null
                                : _rowKeys.putIfAbsent(ex.id!, () => GlobalKey()),
                            onToggle: () {
                              if (isSearching) {
                                return;
                              }
                              setState(() {
                                _expandedPart = _expandedPart == groups[i].partKey
                                    ? null
                                    : groups[i].partKey;
                              });
                            },
                            onTapExercise: (ex) => _openExerciseSheet(exercise: ex),
                          ),
                          if (i != groups.length - 1 || showQuickCreate)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: context.yoursHairlineColor,
                            ),
                        ],
                        if (showQuickCreate)
                          _QuickCreateRow(
                            query: query,
                            onTap: () => _openExerciseSheet(initialName: query),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
