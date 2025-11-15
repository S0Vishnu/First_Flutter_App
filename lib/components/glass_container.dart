import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double alpha;
  final EdgeInsets padding;
  final BorderRadius radius;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 20,
    this.alpha = 0.15, // use alpha instead of opacity
    this.padding = const EdgeInsets.all(16),
    this.radius = const BorderRadius.all(Radius.circular(20)),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: alpha),
            borderRadius: radius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: child,
        ),
      ),
    );

    return onTap == null
        ? container
        : GestureDetector(
            onTap: onTap,
            child: AnimatedScale(
              scale: 1.0,
              duration: const Duration(milliseconds: 120),
              child: container,
            ),
          );
  }
}
