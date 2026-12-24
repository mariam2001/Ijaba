import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:lottie/lottie.dart';

/// A window's hero illustration (`windowIllustration`): an SVG, or for the
/// seasons' windows the designer's Lottie animation (Mariam's, in the
/// illustrations' style). The animation plays once when the card shows the
/// window and rests on its still frame — each is a seamless 5-second loop
/// whose last frame is its first ("still" marker), so it ends where it
/// started — and keeps still with the phone's "remove animations" on.
class WindowArtView extends StatelessWidget {
  const WindowArtView({
    required this.asset,
    required this.width,
    required this.height,
    super.key,
  });

  final String asset;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => asset.endsWith('.json')
      ? _PlayOnce(asset: asset, width: width, height: height)
      : SvgPicture.asset(asset, width: width, height: height);
}

class _PlayOnce extends StatefulWidget {
  const _PlayOnce({
    required this.asset,
    required this.width,
    required this.height,
  });

  final String asset;
  final double width;
  final double height;

  @override
  State<_PlayOnce> createState() => _PlayOnceState();
}

class _PlayOnceState extends State<_PlayOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Lottie.asset(
    widget.asset,
    controller: _controller,
    width: widget.width,
    height: widget.height,
    onLoaded: (composition) {
      _controller.duration = composition.duration;
      if (!Motion.reduced(context)) _controller.forward(from: 0);
    },
  );
}
