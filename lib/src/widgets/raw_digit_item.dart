import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:slide_countdown/src/utils/enum.dart';
import 'package:slide_countdown/src/utils/extensions.dart';
import 'package:slide_countdown/src/utils/utils.dart';

/// The default slide animation duration.
const kDefaultSlideAnimationDuration = Duration(milliseconds: 250);

/// {@template raw_digit_item}
/// Represents an animated digit item that can count up or down
/// based on the provided [duration].
///
/// Example:
/// ```dart
///    RawDigitItem(
///       duration: remainingDuration,
///       timeUnit: TimeUnit.seconds,
///       digitType: DigitType.second,
///       countUp: false,
///     )
/// ```
/// {@endtemplate}
class RawDigitItem extends StatefulWidget {
  /// {@macro raw_digit_item}
  const RawDigitItem({
    required this.duration,
    required this.timeUnit,
    required this.digitType,
    required this.countUp,
    this.slideDirection = SlideDirection.down,
    this.digitsNumber,
    this.style,
    this.slideAnimationDuration,
    this.slideAnimationCurve,
    super.key,
  }) : assert(
          slideAnimationDuration == null ||
              slideAnimationDuration <= const Duration(milliseconds: 500),
          '''
slideAnimationDuration must be less than or equal to 500 milliseconds''',
        );

  /// The duration of the digit.
  final Duration duration;

  /// The time unit of the digit.
  final TimeUnit timeUnit;

  /// The digit type of the digit.
  final DigitType digitType;

  /// The SlideDirection animation of the digit.
  final SlideDirection slideDirection;

  /// Whether to count up or down.
  final bool countUp;

  /// The style of the digit.
  final TextStyle? style;

  /// The custom numbers of digits to display.
  final OverrideDigits? digitsNumber;

  /// The duration of the slide animation.
  /// Defaults to 250 milliseconds.
  final Duration? slideAnimationDuration;

  /// The curve to use for the slide animation.
  /// Defaults to [Curves.linear].
  final Curve? slideAnimationCurve;

  @override
  State<RawDigitItem> createState() => _RawDigitItemState();
}

class _RawDigitItemState extends State<RawDigitItem>
    with TickerProviderStateMixin {
  late final AnimationController _controllerOne;
  late final AnimationController _controllerTwo;
  late Animation<Offset> _offsetAnimationOne;
  late Animation<Offset> _offsetAnimationTwo;

  bool _isOneFirstPlaying = false;
  int _value = 0;
  int _nextValue = 1;

  @override
  void initState() {
    super.initState();
    initOffsetAnimation();
    listenAnimation();
    initValue();
    playAnimation(
      force: true,
    );
  }

  void initValue() {
    _value = digitValue();
    _nextValue = minMax(_value);

    setState(() {});
  }

  int get maxDigit {
    // For the first digit (tens place)
    if (widget.digitType == DigitType.first) {
      switch (widget.timeUnit) {
        case TimeUnit.days:
          return 9;
        case TimeUnit.hours:
          return 2; // Hours go 00-23, so first digit max is 2
        case TimeUnit.minutes:
        case TimeUnit.seconds:
          return 5; // Minutes/seconds go 00-59, so first digit max is 5
      }
    }
    // For the second digit (units place)
    if (widget.timeUnit == TimeUnit.hours) {
      // Hours second digit max depends on the first digit:
      // - If first digit is 2 (20-23), second digit max is 3
      // - If first digit is 0 or 1 (00-19), second digit max is 9
      final hoursFirstDigit = duration.hoursFirstDigit;
      // When counting down and at 0X hours, next will be 2X, so max is 3
      // When counting up and at 2X hours, next will be 0X, so max is 3
      if (widget.countUp) {
        return hoursFirstDigit == 2 ? 3 : 9;
      } else {
        // Counting down: if first digit is 0, we'll roll to 23, so max is 3
        return hoursFirstDigit == 0 ? 3 : 9;
      }
    }
    return 9;
  }

  int minMax(int value) {
    if (widget.countUp) {
      if (value == maxDigit && !currentAndNextIsSame) {
        return 0;
      }

      if (currentAndNextIsSame) {
        return value;
      }

      return value + 1;
    }

    if (value == 0 && !currentAndNextIsSame) {
      return maxDigit;
    }

    if (currentAndNextIsSame) {
      return value;
    }

    return max(value - 1, 0);
  }

  void initOffsetAnimation() {
    final slideAnimationDuration =
        widget.slideAnimationDuration ?? kDefaultSlideAnimationDuration;

    _controllerOne = AnimationController(
      vsync: this,
      duration: slideAnimationDuration,
      debugLabel:
          'RawDigitItem-One-${widget.timeUnit.name}-${widget.digitType.name}',
    );
    _controllerTwo = AnimationController(
      vsync: this,
      duration: slideAnimationDuration,
      debugLabel:
          'RawDigitItem-Two-${widget.timeUnit.name}-${widget.digitType.name}',
    );

    _offsetAnimationOne = Tween<Offset>(
      begin: isDirectionUp ? const Offset(0, 1) : const Offset(0, -1),
      end: isDirectionUp ? const Offset(0, -1) : const Offset(0, 1),
    ).animate(
      _controllerOne,
    );

    _offsetAnimationTwo = Tween<Offset>(
      begin: isDirectionUp ? const Offset(0, 1) : const Offset(0, -1),
      end: isDirectionUp ? const Offset(0, -1) : const Offset(0, 1),
    ).animate(
      _controllerTwo,
    );
  }

  void playAnimation({
    bool force = false,
  }) {
    if (currentAndNextIsSame && !force) return;

    final halfController = halfPlayController();

    _isOneFirstPlaying = _value.isOdd;

    if (halfController != null) {
      playNextHalfController(halfController);
    }

    if (_isOneFirstPlaying) {
      playHalfController(_controllerOne);
    } else {
      playHalfController(_controllerTwo);
    }
  }

  void listenAnimation() {
    _controllerOne.addStatusListener((status) {
      final value = _controllerOne.value;
      if (status == AnimationStatus.completed && value == 1.0) {
        _controllerOne.reset();
      }
    });

    _controllerTwo.addStatusListener((status) {
      final value = _controllerTwo.value;
      if (status == AnimationStatus.completed && value == 1.0) {
        _controllerTwo.reset();
      }
    });
  }

  AnimationController? halfPlayController() {
    final one = _controllerOne.value;
    final two = _controllerTwo.value;

    if (one == 0.5) return _controllerOne;
    if (two == 0.5) return _controllerTwo;

    return null;
  }

  void playHalfController(
    AnimationController controller,
  ) {
    if (!mounted) return;

    controller.animateTo(
      0.5,
      curve: widget.slideAnimationCurve ?? Curves.linear,
      duration: widget.slideAnimationDuration,
    );

    return;
  }

  void playNextHalfController(
    AnimationController controller,
  ) {
    if (!mounted) return;

    final slideAnimationDuration =
        widget.slideAnimationDuration ?? kDefaultSlideAnimationDuration;

    controller.animateTo(
      1,
      curve: widget.slideAnimationCurve ?? Curves.linear,
      duration: slideAnimationDuration,
    );

    return;
  }

  Duration get duration => widget.duration;

  int digitValue([Duration? forceDuration]) {
    var value = 0;
    final record = (widget.timeUnit, widget.digitType);

    switch (record) {
      case (TimeUnit.days, DigitType.daysThousand):
        value = (forceDuration ?? duration).daysThousandDigit;
      case (TimeUnit.days, DigitType.daysHundred):
        value = (forceDuration ?? duration).daysHundredDigit;
      case (TimeUnit.days, DigitType.first):
        value = (forceDuration ?? duration).daysFirstDigit;
      case (TimeUnit.days, DigitType.second):
        value = (forceDuration ?? duration).daysLastDigit;
      case (TimeUnit.hours, DigitType.first):
        value = (forceDuration ?? duration).hoursFirstDigit;
      case (TimeUnit.hours, DigitType.second):
        value = (forceDuration ?? duration).hoursSecondDigit;
      case (TimeUnit.minutes, DigitType.first):
        value = (forceDuration ?? duration).minutesFirstDigit;
      case (TimeUnit.minutes, DigitType.second):
        value = (forceDuration ?? duration).minutesSecondDigit;
      case (TimeUnit.seconds, DigitType.first):
        value = (forceDuration ?? duration).secondsFirstDigit;
      case (TimeUnit.seconds, DigitType.second):
        value = (forceDuration ?? duration).secondsSecondDigit;
      default:
    }

    return value;
  }

  bool get isDirectionUp => widget.slideDirection == SlideDirection.up;

  bool get isWithoutAnimation => widget.slideDirection == SlideDirection.none;

  bool get currentAndNextIsSame {
    if (widget.countUp) {
      return digitValue() ==
          digitValue(
            widget.duration + const Duration(seconds: 1),
          );
    }

    return digitValue() ==
        digitValue(
          widget.duration - const Duration(seconds: 1),
        );
  }

  String digit(int value) =>
      widget.digitsNumber != null ? widget.digitsNumber![value] : '$value';

  @override
  void didUpdateWidget(covariant RawDigitItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    trigerAnimation(oldWidget);
  }

  void trigerAnimation(RawDigitItem oldWidget) {
    final duration = widget.duration;
    final oldDuration = oldWidget.duration;

    if (duration == oldDuration) return;

    initValue();

    playAnimation();
  }

  @override
  void dispose() {
    _controllerOne.dispose();
    _controllerTwo.dispose();
    super.dispose();
  }

  int swapAWB({required bool swap, required int a, required int b}) {
    if (swap) return b;
    return a;
  }

  @override
  Widget build(BuildContext context) {
    if (isWithoutAnimation) {
      return Text(
        digit(_value),
        style: widget.style,
      );
    }

    return ClipRRect(
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _controllerTwo,
            builder: (_, __) {
              final translation = _offsetAnimationTwo.value;
              final countUpValue = !_isOneFirstPlaying ? _nextValue : _value;
              final countDownValue = !_isOneFirstPlaying ? _nextValue : _value;

              return FractionalTranslation(
                translation: translation,
                child: Text(
                  digit(
                    swapAWB(
                      swap: widget.countUp,
                      a: countDownValue,
                      b: countUpValue,
                    ),
                  ),
                  style: widget.style,
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _controllerOne,
            builder: (_, __) {
              final translation = _offsetAnimationOne.value;
              final countUpValue = _isOneFirstPlaying ? _nextValue : _value;
              final countDownValue = _isOneFirstPlaying ? _nextValue : _value;

              return FractionalTranslation(
                translation: translation,
                child: Text(
                  digit(
                    swapAWB(
                      swap: widget.countUp,
                      a: countDownValue,
                      b: countUpValue,
                    ),
                  ),
                  style: widget.style,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
