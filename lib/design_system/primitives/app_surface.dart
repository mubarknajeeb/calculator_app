import 'dart:ui';
import 'package:flutter/material.dart';
import '../tokens/app_identity.dart';
import '../tokens/app_motion_scheme.dart';
import 'app_vector_painter.dart';

class AppSurface extends StatefulWidget {
  final Widget child;
  final AppIdentityTheme? identity;
  final Color? backgroundColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isPressed;
  final bool glowing;
  final bool elevated;

  const AppSurface({
    super.key,
    required this.child,
    this.identity,
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.isPressed = false,
    this.glowing = false,
    this.elevated = false,
  });

  @override
  State<AppSurface> createState() => _AppSurfaceState();
}

class _AppSurfaceState extends State<AppSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _auroraController;

  @override
  void initState() {
    super.initState();
    _auroraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 0.15,
    );
  }

  @override
  void didUpdateWidget(covariant AppSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.glowing && widget.isPressed && !oldWidget.isPressed) {
      _auroraController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _auroraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.identity ??
        Theme.of(context).extension<AppIdentityTheme>() ??
        AppIdentityTheme.auroraGlow;
    final radius = widget.borderRadius ?? theme.radius;
    final baseColor = widget.backgroundColor ??
        (widget.elevated ? theme.elevatedSurfaceColor : theme.surfaceColor);

    Widget content = widget.padding != null
        ? Padding(padding: widget.padding!, child: widget.child)
        : widget.child;

    // 1. Tactile 3D Mechanical Keycap
    if (theme.identityType == AppIdentityType.tactile3d) {
      final depth = widget.isPressed ? 1.0 : 4.0;
      final lipColor = Color.lerp(baseColor, Colors.black, 0.45)!;
      return AnimatedContainer(
        duration: AppMotionScheme.durationOrZero(context, const Duration(milliseconds: 80)),
        padding: EdgeInsets.only(bottom: depth),
        decoration: BoxDecoration(
          color: lipColor,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withAlpha(140),
              offset: Offset(0, widget.isPressed ? 1 : 4),
              blurRadius: widget.isPressed ? 2 : 6,
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(baseColor, Colors.white, 0.08)!,
                baseColor,
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: theme.highlightColor,
              width: 0.9,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: content,
        ),
      );
    }

    // 2. Liquid Glass (Frosted BackdropGroup Blur + Reflective Edge)
    if (theme.identityType == AppIdentityType.liquidGlass) {
      final sigma = theme.blurSigma > 0 ? theme.blurSigma : 12.0;
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  baseColor.withAlpha(widget.isPressed ? 180 : 140),
                  baseColor.withAlpha(widget.isPressed ? 120 : 80),
                ],
              ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: widget.glowing ? theme.accentColor : theme.borderColor,
                width: theme.borderWidth,
              ),
            ),
            child: content,
          ),
        ),
      );
    }

    // 3. Aurora Glow (Rotating SweepGradient border when glowing)
    if (theme.identityType == AppIdentityType.auroraGlow &&
        widget.glowing &&
        !AppMotionScheme.reduceMotion(context)) {
      return RepaintBoundary(
        child: AnimatedBuilder(
          animation: _auroraController,
          builder: (context, child) {
            return CustomPaint(
              painter: AuroraBorderPainter(
                progress: _auroraController.value,
                radius: radius,
                strokeWidth: 2.0,
                colors: [
                  theme.accentColor,
                  theme.secondaryAccentColor,
                  theme.operatorButtonBg,
                  theme.accentColor,
                ],
              ),
              child: child,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: theme.accentColor.withAlpha(55),
                  blurRadius: 16,
                  spreadRadius: 0,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    // 4. Neo-Brutalism (Solid Border + Zero-Blur Hard Offset Shadow)
    if (theme.identityType == AppIdentityType.neoBrutalism) {
      final offset = widget.isPressed ? 0.0 : 4.0;
      return AnimatedContainer(
        duration: AppMotionScheme.durationOrZero(context, const Duration(milliseconds: 70)),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: theme.borderColor,
            width: theme.borderWidth,
          ),
          boxShadow: offset > 0
              ? [
                  BoxShadow(
                    color: theme.shadowColor,
                    offset: Offset(offset, offset),
                    blurRadius: 0,
                  ),
                ]
              : [],
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    // 5. Neumorphism (Opposing Light & Dark Shadows)
    if (theme.identityType == AppIdentityType.neumorphism) {
      return AnimatedContainer(
        duration: AppMotionScheme.durationOrZero(context, AppMotionScheme.fast),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: widget.isPressed
                ? theme.shadowColor
                : theme.highlightColor.withAlpha(110),
            width: 1.0,
          ),
          boxShadow: widget.isPressed
              ? [
                  BoxShadow(
                    color: theme.shadowColor.withAlpha(160),
                    offset: const Offset(1, 1),
                    blurRadius: 3,
                  ),
                ]
              : [
                  BoxShadow(
                    color: theme.highlightColor,
                    offset: const Offset(-4, -4),
                    blurRadius: 9,
                  ),
                  BoxShadow(
                    color: theme.shadowColor,
                    offset: const Offset(4, 4),
                    blurRadius: 10,
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    // 6. Claymorphism (Soft Inflated Highlight & Cushion Shadow)
    if (theme.identityType == AppIdentityType.claymorphism) {
      return AnimatedContainer(
        duration: AppMotionScheme.durationOrZero(context, AppMotionScheme.fast),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(baseColor, Colors.white, widget.isPressed ? 0.04 : 0.14)!,
              baseColor,
              Color.lerp(baseColor, Colors.black, 0.12)!,
            ],
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: theme.highlightColor,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor,
              offset: Offset(0, widget.isPressed ? 2 : 8),
              blurRadius: widget.isPressed ? 6 : 16,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    // 7. Default: Aurora Idle / M3 Expressive / Bento Minimal
    return AnimatedContainer(
      duration: AppMotionScheme.durationOrZero(context, AppMotionScheme.fast),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: widget.glowing ? theme.accentColor : theme.borderColor,
          width: theme.borderWidth,
        ),
        boxShadow: widget.identity?.identityType == AppIdentityType.bentoMinimal ||
                theme.identityType == AppIdentityType.bentoMinimal
            ? []
            : [
                BoxShadow(
                  color: theme.shadowColor.withAlpha(widget.isPressed ? 25 : 50),
                  blurRadius: widget.elevated ? 14 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
