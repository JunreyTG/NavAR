import 'package:flutter/material.dart';
import 'camera_route_trail.dart';
import '../services/ar_guidance_math.dart';

/// Perspective cyan chevrons, smoothly updated from live compass yaw.
class CameraDirectionArrow extends StatefulWidget {
  const CameraDirectionArrow(
      {super.key, required this.yaw, required this.direction});
  final double yaw;
  final CameraDirection direction;

  @override
  State<CameraDirectionArrow> createState() => _CameraDirectionArrowState();
}

class _CameraDirectionArrowState extends State<CameraDirectionArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 850));
  late double _turns = widget.yaw / 360;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void didUpdateWidget(CameraDirectionArrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep turns unwrapped: crossing north must never make a full revolution.
    _turns += ((widget.yaw - oldWidget.yaw + 540) % 360 - 180) / 360;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
        label: 'Next waypoint: ${widget.direction.label}',
        child: SizedBox(
            width: 340,
            height: 400,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                  width: 340,
                  height: 300,
                  child: TweenAnimationBuilder<double>(
                    key: const ValueKey('camera-arrow-rotation'),
                    tween: Tween<double>(end: _turns * 360),
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    builder: (context, yaw, _) => AnimatedBuilder(
                        animation: _pulse,
                        builder: (context, _) =>
                            CameraRouteTrail(yaw: yaw, phase: _pulse.value)),
                  )),
              const SizedBox(height: 16),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  decoration: BoxDecoration(
                      color: const Color(0xE6121820),
                      borderRadius: BorderRadius.circular(24)),
                  child: Text(widget.direction.label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800))),
              const SizedBox(height: 6),
              const Text('NEXT WAYPOINT',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 10, letterSpacing: 1.4)),
            ])));
  }
}
