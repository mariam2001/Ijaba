import 'package:flutter/material.dart';

/// The app's motion: things move when they change and keep still at rest
/// (no looping animations), and nothing moves when the phone's "remove
/// animations" setting is on.
abstract final class Motion {
  static const short = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const long = Duration(milliseconds: 520);

  static const curve = Curves.easeOutCubic;

  /// The phone asks for no animations (accessibility).
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or none when animations are off.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}

/// Fades [child] in and lifts it into place, once, when it first appears —
/// after [delay], so a screen's parts can arrive one after another.
///
/// The delay is part of the animation itself rather than a timer, so a
/// screen that closes early leaves nothing pending.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 450),
    this.offset = const Offset(0, 14),
    super.key,
  });

  /// [Reveal]s for a list's items, each [step] after the one before (up to
  /// a few, so a long list doesn't keep the last waiting).
  static List<Widget> staggered(
    List<Widget> children, {
    Duration start = Duration.zero,
    Duration step = const Duration(milliseconds: 45),
  }) => [
    for (final (i, child) in children.indexed)
      Reveal(delay: start + step * (i < 8 ? i : 8), child: child),
  ];

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Where it starts from, in logical pixels (x follows the reading
  /// direction: positive is towards the end).
  final Offset offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds /
          (widget.delay + widget.duration).inMicroseconds,
      1,
      curve: Motion.curve,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        // The same widgets at rest as in motion, so the child keeps its
        // state when the animation ends.
        final t = _progress.value;
        final dx = widget.offset.dx * (rtl ? -1 : 1);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(dx, widget.offset.dy) * (1 - t),
            child: child,
          ),
        );
      },
    );
  }
}

/// Holds [child]'s last on-screen look while its page is covered by
/// another — Flutter pauses a covered page's animations — so a change made
/// meanwhile (a window finished on the Dua screen over Home) animates when
/// the page shows again, rather than unseen.
class PlayOnScreen extends StatefulWidget {
  const PlayOnScreen({required this.child, super.key});

  final Widget child;

  @override
  State<PlayOnScreen> createState() => _PlayOnScreenState();
}

class _PlayOnScreenState extends State<PlayOnScreen> {
  Widget? _shown;

  @override
  Widget build(BuildContext context) {
    // Rebuilt when the page is covered or shown again (TickerMode).
    if (TickerMode.valuesOf(context).enabled || _shown == null) {
      _shown = widget.child;
    }
    return _shown!;
  }
}

/// Scales [child] in, with a small overshoot, when [shown] turns true —
/// after [delay], built into the animation, so a page coming back into view
/// is in place first — and out when it turns false. Shown or not, it keeps
/// still at rest; with animations off it just appears.
class PopIn extends StatefulWidget {
  const PopIn({
    required this.shown,
    required this.child,
    this.delay = const Duration(milliseconds: 220),
    super.key,
  });

  final bool shown;
  final Widget child;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + Motion.long,
    value: widget.shown ? 1 : 0,
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / (widget.delay + Motion.long).inMicroseconds,
      1,
      curve: Curves.easeOutBack,
    ),
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void didUpdateWidget(PopIn old) {
    super.didUpdateWidget(old);
    if (widget.shown == old.shown) return;
    if (Motion.reduced(context)) {
      _controller.value = widget.shown ? 1 : 0;
    } else if (widget.shown) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// Pages rise gently into place as they fade in — calmer than Material's
/// default slide or zoom.
class SoftRisePageTransitionsBuilder extends PageTransitionsBuilder {
  const SoftRisePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Motion.curve,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
