import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import '../../core/utils/feedback_helper.dart';
import '../tokens/app_identity.dart';
import '../tokens/app_motion_scheme.dart';

class AppPressable extends StatefulWidget {
  final Widget Function(BuildContext context, bool isPressed) builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AppIdentityTheme? identity;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const AppPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.identity,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: 0.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    if (AppMotionScheme.reduceMotion(context)) {
      _controller.value = target;
      return;
    }

    final simulation = SpringSimulation(
      AppMotionScheme.spatialFast,
      _controller.value,
      target,
      _controller.velocity,
    );
    _controller.animateWith(simulation);
  }

  void _handlePointerDown(PointerDownEvent _) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    setState(() => _isPressed = true);
    _animateTo(1.0);
  }

  void _handlePointerRelease() {
    if (!_isPressed) return;
    setState(() => _isPressed = false);
    _animateTo(0.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.identity ??
        Theme.of(context).extension<AppIdentityTheme>() ??
        AppIdentityTheme.auroraGlow;

    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerUp: (_) => _handlePointerRelease(),
      onPointerCancel: (_) => _handlePointerRelease(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null
            ? null
            : () {
                FeedbackHelper.tap(
                  hapticsEnabled: widget.hapticsEnabled,
                  soundEnabled: widget.soundEnabled,
                );
                widget.onTap!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                FeedbackHelper.medium(
                  hapticsEnabled: widget.hapticsEnabled,
                  soundEnabled: widget.soundEnabled,
                );
                widget.onLongPress!();
              },
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value.clamp(0.0, 1.3);

            switch (theme.identityType) {
              case AppIdentityType.neoBrutalism:
                return Transform.translate(
                  offset: Offset(t * 3.5, t * 3.5),
                  child: child,
                );
              case AppIdentityType.tactile3d:
                return Transform.translate(
                  offset: Offset(0, t * 3.0),
                  child: child,
                );
              case AppIdentityType.claymorphism:
                final sx = 1.0 + (t * 0.025);
                final sy = 1.0 - (t * 0.055);
                return Transform.scale(
                  scaleX: sx,
                  scaleY: sy,
                  child: child,
                );
              default:
                final scale = 1.0 - (t * 0.05);
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
            }
          },
          child: widget.builder(context, _isPressed),
        ),
      ),
    );
  }
}
