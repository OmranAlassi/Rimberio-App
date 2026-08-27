import 'package:flutter/material.dart';
import 'package:service_provider/core/animation/app_motion.dart';

class AppAppear extends StatelessWidget {
  const AppAppear({
    super.key,
    required this.child,
    this.duration = AppMotion.content,
    this.offset = 18,
  });

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: AppMotion.easeOut,
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * offset),
            child: animatedChild,
          ),
        );
      },
      child: child,
    );
  }
}
