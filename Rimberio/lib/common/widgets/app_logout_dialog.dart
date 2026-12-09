import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_fonts/google_fonts.dart';

import '../../core/animation/app_motion.dart';
import '../../core/const/app_color.dart';
import '../../core/const/app_text_style.dart';

void showLogoutConfirmDialog({required VoidCallback onConfirm}) {
  Get.dialog(
    AppLogoutConfirmDialog(onConfirm: onConfirm),
    barrierColor: const Color(0x80000000),
    barrierDismissible: true,
    useSafeArea: true,
    transitionDuration: AppMotion.dialog,
    transitionCurve: AppMotion.easeOut,
  );
}

void _closeDialog() {
  if (Get.isDialogOpen ?? false) {
    Get.back();
  }
}

class AppLogoutConfirmDialog extends StatelessWidget {
  const AppLogoutConfirmDialog({super.key, required this.onConfirm});

  final VoidCallback onConfirm;

  static const double _designWidth = 343;
  static const double _designHeight = 160;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.dialog,
        curve: AppMotion.easeOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.92 + (0.08 * value), child: child),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: _designWidth,
            height: _designHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              'Are you sure you want to log out ?'.tr(),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.lato(
                                color: AppColor.secondaryColor_400,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 36,
                                child: OutlinedButton(
                                  onPressed: _closeDialog,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppColor.secondaryColor_400,
                                    backgroundColor: Colors.white,
                                    elevation: 0,
                                    side: BorderSide(
                                      color: AppColor.secondaryColor_400,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: AppTextStyle.lato2(
                                    'Cancel'.tr(),
                                    AppColor.secondaryColor_400,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 36,
                                child: ElevatedButton(
                                  onPressed: onConfirm,
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: AppColor.green_500,
                                    foregroundColor: Colors.white,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: AppTextStyle.lato2(
                                    'Confirm'.tr(),
                                    const Color(0xFFFFFFFF),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: IconButton(
                      onPressed: _closeDialog,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      icon: const Icon(
                        Icons.close,
                        size: 22,
                        color: Color(0xFFBFCBE3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
