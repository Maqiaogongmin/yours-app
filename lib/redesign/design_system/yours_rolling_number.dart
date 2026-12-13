library;

import 'dart:async';

import 'package:flutter/material.dart';

/// Formats a whole number with ASCII thousands separators (`1,234`).
String formatYoursWholeNumber(num value) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  if (rounded < 0) {
    buffer.write('-');
  }
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Rolling mechanical-drum numeric display matching the Yours prototype.
///
/// Keys are numbered from the units place right-to-left (`d0`, `d1`, ...,
/// `s3`, ...) so existing digits roll smoothly in place when the digit count
/// grows or shrinks.
class YoursRollingNumber extends StatelessWidget {
  const YoursRollingNumber({
    super.key,
    required this.value,
    required this.style,
    this.format = formatYoursWholeNumber,
  });

  final num value;
  final TextStyle style;
  final String Function(num) format;

  @override
  Widget build(BuildContext context) {
    final text = format(value);
    final chars = text.characters.toList();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final fontSize = style.fontSize ?? 16.0;
    final lineHeight = fontSize * (style.height ?? 1.0);
    final digitSize = _measureText('0', style);
    final digitWidth = digitSize.width;

    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < chars.length; i++)
              _buildSlot(
                chars[i],
                place: chars.length - 1 - i,
                digitWidth: digitWidth,
                lineHeight: lineHeight,
                disableAnimations: disableAnimations,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlot(
    String ch, {
    required int place,
    required double digitWidth,
    required double lineHeight,
    required bool disableAnimations,
  }) {
    final digit = int.tryParse(ch);
    if (digit != null) {
      return _RollingDigitDrum(
        key: ValueKey('d$place'),
        digit: digit,
        place: place,
        digitWidth: digitWidth,
        lineHeight: lineHeight,
        style: style,
        disableAnimations: disableAnimations,
      );
    }
    return SizedBox(
      key: ValueKey('s$place'),
      height: lineHeight,
      child: Center(
        child: Text(
          ch,
          textScaler: TextScaler.noScaling,
          style: style,
        ),
      ),
    );
  }

  Size _measureText(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    return painter.size;
  }
}

class _RollingDigitDrum extends StatefulWidget {
  const _RollingDigitDrum({
    super.key,
    required this.digit,
    required this.place,
    required this.digitWidth,
    required this.lineHeight,
    required this.style,
    required this.disableAnimations,
  });

  final int digit;
  final int place;
  final double digitWidth;
  final double lineHeight;
  final TextStyle style;
  final bool disableAnimations;

  @override
  State<_RollingDigitDrum> createState() => _RollingDigitDrumState();
}

class _RollingDigitDrumState extends State<_RollingDigitDrum>
    with SingleTickerProviderStateMixin {
  static const _rollDuration = Duration(milliseconds: 900);
  static const _rollCurve = Cubic(0.2, 1.2, 0.3, 1.0);

  late final AnimationController _rollController;
  late Animation<double> _digitAnimation;
  Timer? _delayTimer;
  double _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _rollController = AnimationController(vsync: this, duration: _rollDuration);

    if (widget.disableAnimations) {
      _currentValue = widget.digit.toDouble();
      _digitAnimation = AlwaysStoppedAnimation<double>(_currentValue);
    } else {
      _currentValue = 0;
      _digitAnimation = AlwaysStoppedAnimation<double>(0);
      if (widget.digit > 0) {
        _scheduleRollTo(widget.digit.toDouble());
      }
    }
    _rollController.addListener(_syncCurrentValue);
  }

  void _syncCurrentValue() {
    _currentValue = _digitAnimation.value;
  }

  void _scheduleRollTo(double target) {
    _delayTimer?.cancel();
    if (widget.disableAnimations) {
      _rollController.stop();
      setState(() {
        _currentValue = target;
        _digitAnimation = AlwaysStoppedAnimation<double>(target);
      });
      return;
    }

    final delay = Duration(milliseconds: widget.place * 30);
    if (delay == Duration.zero) {
      _startRoll(target);
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) {
          _startRoll(target);
        }
      });
    }
  }

  void _startRoll(double target) {
    final from = _currentValue;
    _digitAnimation = Tween<double>(begin: from, end: target).animate(
      CurvedAnimation(parent: _rollController, curve: _rollCurve),
    );
    _rollController.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(_RollingDigitDrum oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disableAnimations && !oldWidget.disableAnimations) {
      _delayTimer?.cancel();
      _rollController.stop();
      _currentValue = widget.digit.toDouble();
      _digitAnimation = AlwaysStoppedAnimation<double>(_currentValue);
      return;
    }
    if (widget.digit != oldWidget.digit) {
      _scheduleRollTo(widget.digit.toDouble());
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _rollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.digitWidth,
      height: widget.lineHeight,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: widget.digitWidth,
          maxWidth: widget.digitWidth,
          minHeight: widget.lineHeight * 10,
          maxHeight: widget.lineHeight * 10,
          child: AnimatedBuilder(
            animation: _rollController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, -_digitAnimation.value * widget.lineHeight),
                child: child,
              );
            },
            child: RepaintBoundary(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var d = 0; d <= 9; d++)
                    SizedBox(
                      width: widget.digitWidth,
                      height: widget.lineHeight,
                      child: Center(
                        child: Text(
                          '$d',
                          textScaler: TextScaler.noScaling,
                          style: widget.style,
                        ),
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
