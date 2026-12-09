import 'package:flutter/material.dart';

import '../../core/const/app_color.dart';
import 'app_press_scale.dart';

class AppElevatedbutton2 extends StatelessWidget {
  const AppElevatedbutton2({
    super.key,
    required this.child,
    required this.onPressed,
    required this.width,
    required this.borderRadius,
  });
  final Widget? child;
  final void Function()? onPressed;
  final double width;
  final BorderRadiusGeometry borderRadius;
  @override
  Widget build(BuildContext context) {
    return AppPressScale(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          overlayColor: const Color(0x26FF8C33),
          shadowColor: Colors.transparent,
          backgroundColor: AppColor.purple_50,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(color: AppColor.secondaryColor_400, width: 1),
          ),
          elevation: 0,
          fixedSize: Size(width, 42),
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}
