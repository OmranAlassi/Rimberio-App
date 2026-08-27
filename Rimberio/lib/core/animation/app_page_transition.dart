import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:service_provider/core/animation/app_motion.dart';

class AppFadeSlideTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final begin = Offset(isRtl ? -0.05 : 0.05, 0.02);
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve ?? AppMotion.easeOut,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
