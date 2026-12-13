library;

import 'package:flutter/material.dart';
import 'package:yours/redesign/data/local_training_models.dart';
import 'package:yours/redesign/design_system/yours_design_tokens.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';

/// Swipeable monthly calendar card on the Home page.
class YoursHomeCalendarCard extends StatefulWidget {
  const YoursHomeCalendarCard({
    super.key,
    required this.visibleMonth,
    required this.selectedDate,
    required this.today,
    required this.recordsForMonth,
    required this.onMonthChanged,
    required this.onDaySelected,
    required this.onJumpToday,
    this.firstWeekday = DateTime.monday,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final Map<DateTime, LocalTrainingDailyRecord>? Function(DateTime month) recordsForMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onJumpToday;
  final int firstWeekday;

  @override
  State<YoursHomeCalendarCard> createState() => _YoursHomeCalendarCardState();
}

class _YoursHomeCalendarCardState extends State<YoursHomeCalendarCard> {
  static const int _anchorPage = 12 * 200;
  static const double _rowHeight = 46;

  late final DateTime _anchorMonth;
  late final PageController _pageController;
  late int _currentPage;
  bool _ignoringProgrammaticPage = false;

  @override
  void initState() {
    super.initState();
    _anchorMonth = DateTime(widget.today.year, widget.today.month);
    _currentPage = _pageForMonth(widget.visibleMonth);
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void didUpdateWidget(YoursHomeCalendarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final desired = _pageForMonth(widget.visibleMonth);
    if (desired != _currentPage && _pageController.hasClients) {
      final isScrolling = _pageController.position.isScrollingNotifier.value;
      if (!isScrolling) {
        _currentPage = desired;
        _pageController.jumpToPage(desired);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _pageForMonth(DateTime month) =>
      _anchorPage + (month.year - _anchorMonth.year) * 12 + (month.month - _anchorMonth.month);

  DateTime _monthForPage(int page) =>
      DateTime(_anchorMonth.year, _anchorMonth.month + (page - _anchorPage));

  void _handleJumpToday() {
    final todayMonth = DateTime(widget.today.year, widget.today.month);
    final targetPage = _pageForMonth(todayMonth);
    final diff = (targetPage - _currentPage).abs();
    widget.onJumpToday();
    if (!_pageController.hasClients || diff == 0) {
      return;
    }
    if (diff == 1) {
      _currentPage = targetPage;
      _pageController.animateToPage(
        targetPage,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    _ignoringProgrammaticPage = true;
    _currentPage = targetPage;
    _pageController.jumpToPage(targetPage);
    _ignoringProgrammaticPage = false;
  }

  Widget _buildHeader(
    BuildContext context,
    YoursPalette palette,
    bool showTodayChip,
    bool disableAnimations,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.homeMonthTitle(widget.visibleMonth.year, widget.visibleMonth.month),
            style: TextStyle(
              fontFamily: 'RobotoCondensed',
              fontSize: 18,
              fontVariations: const [FontVariation('wght', 800)],
              color: palette.fg,
            ),
          ),
        ),
        IgnorePointer(
          ignoring: !showTodayChip,
          child: AnimatedOpacity(
            opacity: showTodayChip ? 1.0 : 0.0,
            duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
            child: AnimatedScale(
              scale: showTodayChip ? 1.0 : 0.85,
              duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: GestureDetector(
                key: const ValueKey('home-jump-today'),
                onTap: _handleJumpToday,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: palette.panel,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    context.l10n.homeToday,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: palette.fg),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final rawWeekdays = context.l10n.homeWeekdays.split(RegExp(r'[,、]'));
    final startOffset = (widget.firstWeekday - 1) % rawWeekdays.length;
    final weekdays = [
      for (var i = 0; i < rawWeekdays.length; i++)
        rawWeekdays[(startOffset + i) % rawWeekdays.length],
    ];
    final todayDate = _dateOnly(widget.today);
    final todayMonth = DateTime(todayDate.year, todayDate.month);
    final showTodayChip =
        _dateOnly(widget.selectedDate) != todayDate ||
        DateTime(widget.visibleMonth.year, widget.visibleMonth.month) != todayMonth;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        boxShadow: context.yoursCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        children: [
          _buildHeader(context, palette, showTodayChip, disableAnimations),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final label in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      label.trim(),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: palette.subtle),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: _rowHeight * 6,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                if (_ignoringProgrammaticPage) {
                  return;
                }
                _currentPage = page;
                widget.onMonthChanged(_monthForPage(page));
              },
              itemBuilder: (context, page) {
                final month = _monthForPage(page);
                return _CalendarMonthGrid(
                  month: month,
                  selectedDate: widget.selectedDate,
                  today: todayDate,
                  records: widget.recordsForMonth(month) ?? const {},
                  rowHeight: _rowHeight,
                  firstWeekday: widget.firstWeekday,
                  onDaySelected: widget.onDaySelected,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarMonthGrid extends StatelessWidget {
  const _CalendarMonthGrid({
    required this.month,
    required this.selectedDate,
    required this.today,
    required this.records,
    required this.rowHeight,
    required this.firstWeekday,
    required this.onDaySelected,
  });

  final DateTime month;
  final DateTime selectedDate;
  final DateTime today;
  final Map<DateTime, LocalTrainingDailyRecord> records;
  final double rowHeight;
  final int firstWeekday;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leadingBlanks = (DateTime(month.year, month.month, 1).weekday - firstWeekday) % 7;
    final selectedKey = _dateOnly(selectedDate);

    return Column(
      children: [
        for (var row = 0; row < 6; row++)
          SizedBox(
            height: rowHeight,
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildCell(
                      context: context,
                      slot: row * 7 + col,
                      leadingBlanks: leadingBlanks,
                      daysInMonth: daysInMonth,
                      selectedKey: selectedKey,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCell({
    required BuildContext context,
    required int slot,
    required int leadingBlanks,
    required int daysInMonth,
    required DateTime selectedKey,
  }) {
    final dayNumber = slot - leadingBlanks + 1;
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox.shrink();
    }
    final cellDate = DateTime(month.year, month.month, dayNumber);
    final record = records[cellDate];
    final hasWorkout = record != null &&
        (record.sessionCount > 0 || record.setCount > 0 || record.freeRecordCount > 0);
    return _CalendarDayCell(
      date: cellDate,
      selected: cellDate == selectedKey,
      isToday: cellDate == today,
      isFuture: cellDate.isAfter(today),
      hasWorkout: hasWorkout,
      onTap: () => onDaySelected(cellDate),
    );
  }
}

class _CalendarDayCell extends StatefulWidget {
  const _CalendarDayCell({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.isFuture,
    required this.hasWorkout,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final bool isFuture;
  final bool hasWorkout;
  final VoidCallback onTap;

  @override
  State<_CalendarDayCell> createState() => _CalendarDayCellState();
}

class _CalendarDayCellState extends State<_CalendarDayCell> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed != next && mounted) {
      setState(() => _pressed = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final semantics = StringBuffer('${widget.date.month}/${widget.date.day}')
      ..write(widget.hasWorkout ? ', ${l10n.homeTrainedSemantics}' : '')
      ..write(widget.selected ? ', ${l10n.homeSelectedSemantics}' : '');
    final textColor = widget.selected
        ? palette.bg
        : (widget.isFuture ? palette.subtle : palette.fg);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: semantics.toString(),
      child: GestureDetector(
        key: ValueKey('home-day-${widget.date.year}-${widget.date.month}-${widget.date.day}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (!widget.selected) {
            _setPressed(true);
          }
        },
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.selected ? null : widget.onTap,
        child: Center(
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1.0,
            duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 160),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: widget.selected ? palette.fg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: !widget.selected && widget.isToday
                    ? Border.all(color: palette.fg.withValues(alpha: 0.40), width: 1.5)
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      '${widget.date.day}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            widget.selected || widget.isToday ? FontWeight.w800 : FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (!widget.selected && widget.hasWorkout)
                    Positioned(
                      bottom: 4,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
