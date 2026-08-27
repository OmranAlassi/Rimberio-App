import 'package:flutter/material.dart';
import 'package:service_provider/common/widgets/app_appear.dart';
import 'package:service_provider/core/const/app_color.dart';

class AppPositioned extends StatelessWidget {
  const AppPositioned({
    super.key,
    required this.child,
    required this.top,
    this.padding,
    this.onRefresh,
  });
  final Widget child;
  final double top;
  final EdgeInsetsGeometry? padding;

  /// When given, the page can be pulled down to reload its data
  final Future<void> Function()? onRefresh;
  @override
  Widget build(BuildContext context) {
    Widget scrollable = SingleChildScrollView(
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      child: child,
    );

    if (onRefresh != null) {
      scrollable = RefreshIndicator(
        onRefresh: onRefresh!,
        color: AppColor.secondaryColor_400,
        backgroundColor: AppColor.purple_50,
        displacement: 24,
        child: scrollable,
      );
    }

    return Positioned(
      top: top,
      left: 0,
      right: 0,
      bottom: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
        child: Container(
          color: Colors.white,
          child: Padding(
            padding: padding ?? EdgeInsets.all(0),
            child: AppAppear(child: scrollable),
          ),
        ),
      ),
    );
  }
}
