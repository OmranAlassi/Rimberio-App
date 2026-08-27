import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:service_provider/core/const/app_icon.dart';

/// Back arrow that mirrors itself in Arabic, so it always points backwards.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onTap, this.icon});

  final VoidCallback onTap;

  /// Defaults to the plain arrow, pass [AppIcon.frame] for the framed one
  final String? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SvgPicture.asset(
        icon ?? AppIcon.back_out,
        matchTextDirection: true,
      ),
    );
  }
}
