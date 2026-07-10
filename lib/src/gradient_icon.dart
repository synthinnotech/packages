import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The shape of gradient used to fill a [GradientIcon].
enum GradientIconStyle {
  /// A straight gradient between [GradientIcon.begin] and [GradientIcon.end].
  linear,

  /// A gradient radiating from the center of the icon outward.
  radial,

  /// A gradient that sweeps around the center of the icon.
  sweep,
}

/// Looping animations available for [GradientIcon], tuned for icon-sized
/// content rather than full pages or cards.
enum GradientIconAnimation {
  /// Gently scales up and down, like a heartbeat.
  pulse,

  /// Rotates continuously.
  rotate,

  /// A light band sweeps across the icon, like a glint of shine.
  shimmer,

  /// Hops up and back down, e.g. for notification-style icons.
  bounce,

  /// Rocks side to side, e.g. for alert/attention icons.
  wiggle,

  /// Fades in and out.
  fade,
}

/// An [IconData] rendered with a gradient fill and a soft drop
/// shadow + highlight pair, giving it a raised, glossy, 3D look.
///
/// Colors, shadow and highlight all fall back to a light/dark aware default
/// palette based on `Theme.of(context).brightness`, but can be fully
/// overridden.
///
/// ```dart
/// GradientIcon(
///   Icons.favorite,
///   size: 48,
///   colors: const [Color(0xFFFF5F6D), Color(0xFFFFC371)],
/// )
/// ```
///
/// Pass [animate] `true` together with [animationType] to loop one of the
/// [GradientIconAnimation]s; both are required for an animation to run, so
/// existing usages stay static by default.
///
/// ```dart
/// GradientIcon(
///   Icons.notifications,
///   animate: true,
///   animationType: GradientIconAnimation.bounce,
/// )
/// ```
class GradientIcon extends StatefulWidget {
  GradientIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.colors,
    this.darkColors,
    this.style = GradientIconStyle.linear,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.shadowColor,
    this.shadowBlurRadius = 6,
    this.shadowOffset = const Offset(2, 4),
    this.shadowOpacity = 0.45,
    this.highlightColor,
    this.highlightOffset = const Offset(-1.5, -2.5),
    this.highlightOpacity = 0.55,
    this.enableShadow = true,
    this.enableHighlight = true,
    this.animate = false,
    this.animationType,
    this.animationDuration = const Duration(milliseconds: 1000),
    this.animationCurve = Curves.easeInOut,
  }) : assert(size > 0, 'size must be greater than 0'),
       assert(
         colors == null || colors.isNotEmpty,
         'colors must not be empty',
       );

  /// The icon glyph to render.
  final IconData icon;

  /// The width and height of the icon.
  final double size;

  /// Gradient colors used in light theme (and dark theme too, unless
  /// [darkColors] is also provided). Must have at least one color; a single
  /// color renders as a solid fill.
  final List<Color>? colors;

  /// Gradient colors used when `Theme.of(context).brightness` is
  /// [Brightness.dark]. Falls back to [colors] when null.
  final List<Color>? darkColors;

  /// The shape of the gradient fill.
  final GradientIconStyle style;

  /// Start alignment for [GradientIconStyle.linear] gradients.
  final AlignmentGeometry begin;

  /// End alignment for [GradientIconStyle.linear] gradients.
  final AlignmentGeometry end;

  /// Color of the drop shadow cast behind the icon. Defaults to a
  /// theme-aware black.
  final Color? shadowColor;

  /// Blur sigma applied to the drop shadow.
  final double shadowBlurRadius;

  /// Offset of the drop shadow relative to the icon, controlling the
  /// apparent direction of the light source.
  final Offset shadowOffset;

  /// Opacity applied to [shadowColor].
  final double shadowOpacity;

  /// Color of the highlight rendered opposite the shadow, simulating light
  /// catching a raised edge. Defaults to white.
  final Color? highlightColor;

  /// Offset of the highlight relative to the icon, typically opposite
  /// [shadowOffset].
  final Offset highlightOffset;

  /// Opacity applied to [highlightColor].
  final double highlightOpacity;

  /// Whether to render the drop shadow layer.
  final bool enableShadow;

  /// Whether to render the highlight layer.
  final bool enableHighlight;

  /// Enables the loop selected by [animationType]. Both [animate] and
  /// [animationType] must be set for any animation to play.
  final bool animate;

  /// Which loop to play. Ignored unless [animate] is `true`.
  final GradientIconAnimation? animationType;

  /// Duration of a single animation cycle.
  final Duration animationDuration;

  /// Easing curve applied to [pulse], [bounce], [wiggle] and [fade].
  /// [rotate] and [shimmer] always run linearly.
  final Curve animationCurve;

  static const List<Color> _defaultLightColors = [
    Color(0xFF6C63FF),
    Color(0xFF3F3AA3),
  ];

  static const List<Color> _defaultDarkColors = [
    Color(0xFFA79BFF),
    Color(0xFF6C63FF),
  ];

  @override
  State<GradientIcon> createState() => _GradientIconState();
}

class _GradientIconState extends State<GradientIcon>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  bool get _isAnimating => widget.animate && widget.animationType != null;

  bool get _isContinuous =>
      widget.animationType == GradientIconAnimation.rotate ||
      widget.animationType == GradientIconAnimation.shimmer;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(GradientIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate ||
        oldWidget.animationType != widget.animationType ||
        oldWidget.animationDuration != widget.animationDuration) {
      _syncController();
    }
  }

  void _syncController() {
    if (!_isAnimating) {
      _controller?.dispose();
      _controller = null;
      return;
    }

    _controller?.dispose();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..addListener(() => setState(() {}));

    if (_isContinuous) {
      _controller!.repeat();
    } else {
      _controller!.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconWidget = _buildIcon(context);

    if (!_isAnimating) return iconWidget;

    final t = _isContinuous
        ? _controller!.value
        : widget.animationCurve.transform(_controller!.value);

    switch (widget.animationType!) {
      case GradientIconAnimation.pulse:
        return Transform.scale(scale: 1 + 0.15 * t, child: iconWidget);
      case GradientIconAnimation.rotate:
        return Transform.rotate(angle: t * 2 * math.pi, child: iconWidget);
      case GradientIconAnimation.bounce:
        return Transform.translate(
          offset: Offset(0, -0.35 * widget.size * t),
          child: iconWidget,
        );
      case GradientIconAnimation.wiggle:
        return Transform.rotate(angle: (t - 0.5) * 0.35, child: iconWidget);
      case GradientIconAnimation.fade:
        return Opacity(opacity: 0.35 + 0.65 * t, child: iconWidget);
      case GradientIconAnimation.shimmer:
        return Stack(
          alignment: Alignment.center,
          children: [
            iconWidget,
            IgnorePointer(
              child: ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                  stops: const [0.35, 0.5, 0.65],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  transform: _SlidingGradientTransform(t * 3 - 1.5),
                ).createShader(bounds),
                child: Icon(widget.icon, size: widget.size, color: Colors.white),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildIcon(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final effectiveColors =
        (isDark ? widget.darkColors ?? widget.colors : widget.colors) ??
        (isDark
            ? GradientIcon._defaultDarkColors
            : GradientIcon._defaultLightColors);
    final resolvedColors = effectiveColors.length == 1
        ? [effectiveColors.first, effectiveColors.first]
        : effectiveColors;

    final effectiveShadowColor = widget.shadowColor ?? Colors.black;
    final effectiveHighlightColor = widget.highlightColor ?? Colors.white;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.enableShadow)
            Transform.translate(
              offset: widget.shadowOffset,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: widget.shadowBlurRadius,
                  sigmaY: widget.shadowBlurRadius,
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: effectiveShadowColor.withValues(
                    alpha: widget.shadowOpacity,
                  ),
                ),
              ),
            ),
          if (widget.enableHighlight)
            Transform.translate(
              offset: widget.highlightOffset,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: effectiveHighlightColor.withValues(
                    alpha: widget.highlightOpacity,
                  ),
                ),
              ),
            ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) =>
                _buildGradient(resolvedColors).createShader(bounds),
            child: Icon(widget.icon, size: widget.size, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Gradient _buildGradient(List<Color> colors) {
    switch (widget.style) {
      case GradientIconStyle.linear:
        return LinearGradient(
          begin: widget.begin,
          end: widget.end,
          colors: colors,
        );
      case GradientIconStyle.radial:
        return RadialGradient(colors: colors);
      case GradientIconStyle.sweep:
        return SweepGradient(colors: colors);
    }
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}
