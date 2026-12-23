import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether to show still pictures, because the player or the phone asks for
/// it.
bool lessMotionOf(BuildContext context, WidgetRef ref) =>
    MediaQuery.disableAnimationsOf(context) ||
    ref.watch(settingsProvider.select((settings) => settings.lessMotion));

/// Runs a little past its end and swings back, like something on a spring.
class Springy extends Curve {
  const new([this.swings = 8]);

  /// More swings also go further past the end.
  final double swings;

  @override
  double transformInternal(double t) => 1 - exp(-7 * t) * cos(swings * t);
}

/// A shorter word for the part of [t] between [from] and [to], from 0 to 1.
double partOf(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0, 1).toDouble();

/// Fades and slides its child into place when it first appears.
class Entrance extends ConsumerStatefulWidget {
  const new({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.from = const Offset(0, 18),
    this.scaleFrom = 1,
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// How far from its place the child starts.
  final Offset from;

  /// How large the child starts.
  final double scaleFrom;
  final Curve curve;

  @override
  ConsumerState<Entrance> createState() => _EntranceState();
}

class _EntranceState extends ConsumerState<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (lessMotionOf(context, ref)) {
      _time.value = 1;
    } else {
      _time.forward();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    child: widget.child,
    builder: (context, child) {
      final total = _time.duration!.inMicroseconds;
      final t = partOf(_time.value, widget.delay.inMicroseconds / total, 1);
      return Arriving(
        amount: widget.curve.transform(t),
        opacity: Curves.easeOut.transform(partOf(t, 0, 0.6)),
        from: widget.from,
        scaleFrom: widget.scaleFrom,
        child: child!,
      );
    },
  );
}

/// One moment of an entrance.
class Arriving extends StatelessWidget {
  const new({
    required this.amount,
    required this.child,
    this.opacity,
    this.from = const Offset(0, 18),
    this.scaleFrom = 1,
    super.key,
  });

  /// From 0, away and invisible, to 1, in place. It may go past 1.
  final double amount;

  /// Follows [amount] when null.
  final double? opacity;
  final Offset from;
  final double scaleFrom;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: (opacity ?? amount).clamp(0, 1),
    child: Transform.translate(
      offset: from * (1 - amount),
      child: Transform.scale(
        scale: scaleFrom + (1 - scaleFrom) * amount,
        child: child,
      ),
    ),
  );
}

/// Makes its child jump up in size whenever [trigger] changes to something
/// other than null.
class Pop extends ConsumerStatefulWidget {
  const new({
    required this.trigger,
    required this.child,
    this.delay = Duration.zero,
    this.size = 0.12,
    super.key,
  });

  final Object? trigger;
  final Duration delay;

  /// How much the child grows at most.
  final double size;
  final Widget child;

  @override
  ConsumerState<Pop> createState() => _PopState();
}

class _PopState extends ConsumerState<Pop> with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 420);

  late final AnimationController _time = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(Pop old) {
    super.didUpdateWidget(old);
    if (widget.trigger == old.trigger || widget.trigger == null) return;
    if (lessMotionOf(context, ref)) return;
    _time
      ..duration = widget.delay + _length
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  double get _scale {
    final total = widget.delay + _length;
    final t = partOf(
      _time.value,
      widget.delay.inMicroseconds / total.inMicroseconds,
      1,
    );
    // Up fast, then a small swing below and back.
    return 1 + widget.size * 1.45 * sin(2 * pi * t) * exp(-3.2 * t);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    child: widget.child,
    builder: (context, child) => Transform.scale(scale: _scale, child: child),
  );
}

/// Shakes its child from side to side when [active] turns true.
class Shake extends ConsumerStatefulWidget {
  const new({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  ConsumerState<Shake> createState() => _ShakeState();
}

class _ShakeState extends ConsumerState<Shake>
    with SingleTickerProviderStateMixin {
  static const double _distance = 9;

  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (!widget.active || old.active || lessMotionOf(context, ref)) return;
    _time.forward(from: 0);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    child: widget.child,
    builder: (context, child) {
      final t = _time.value;
      return Transform.translate(
        offset: Offset(_distance * sin(6 * pi * t) * (1 - t) * (1 - t), 0),
        child: child,
      );
    },
  );
}

/// Sinks a little under the finger and springs back.
class Pressable extends ConsumerStatefulWidget {
  const new({
    required this.child,
    this.enabled = true,
    this.depth = 0.05,
    super.key,
  });

  final bool enabled;

  /// How much smaller the child gets.
  final double depth;
  final Widget child;

  @override
  ConsumerState<Pressable> createState() => _PressableState();
}

class _PressableState extends ConsumerState<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 70),
    reverseDuration: const Duration(milliseconds: 320),
  )..addStatusListener(_letGo);
  bool _isHeld = false;

  /// Comes back only after going all the way down, so that a very short tap
  /// shows too.
  void _letGo(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_isHeld) _press.reverse();
  }

  void _down(PointerDownEvent _) {
    if (!widget.enabled || lessMotionOf(context, ref)) return;
    _isHeld = true;
    _press.forward();
  }

  void _up(PointerEvent _) {
    _isHeld = false;
    _letGo(_press.status);
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  double get _depth => _press.status == AnimationStatus.reverse
      ? 1 - const Springy(9).transform(1 - _press.value)
      : Curves.easeOut.transform(_press.value);

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: AnimatedBuilder(
      animation: _press,
      child: widget.child,
      builder: (context, child) =>
          Transform.scale(scale: 1 - widget.depth * _depth, child: child),
    ),
  );
}

/// Builds a picture that glides to [value] whenever it changes.
class Glide extends ConsumerWidget {
  const new({
    required this.value,
    required this.builder,
    this.from,
    this.duration = const Duration(milliseconds: 260),
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final double value;

  /// Where it starts the first time. Without this it starts in place.
  final double? from;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      TweenAnimationBuilder<double>(
        tween: Tween(begin: from, end: value),
        duration: lessMotionOf(context, ref) ? Duration.zero : duration,
        curve: curve,
        builder: (context, value, _) => builder(context, value),
      );
}
