import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/common/widgets/app_elevatedbutton.dart';
import 'package:service_provider/common/widgets/app_positioned.dart';
import 'package:service_provider/core/const/app_color.dart';
import 'package:service_provider/core/const/app_icon.dart';
import 'package:service_provider/core/const/app_image.dart';
import 'package:service_provider/core/const/app_text_style.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';
import 'package:service_provider/features/auth/business_logic_layer/otp_controller.dart';
import 'package:service_provider/features/auth/data_layer/saved_login.dart';
import 'package:service_provider/features/auth/presentation_layer/widgets/custom_pinput.dart';
import 'package:service_provider/common/widgets/app_back_button.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({
    super.key,
    required this.phone,
    this.forPasswordReset = false,
  });
  final String phone;
  final bool forPasswordReset;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final AuthController authController = Get.put(AuthController());
  final OtpController otpController = Get.put(OtpController());
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController verifycontroller = TextEditingController();

  @override
  void dispose() {
    verifycontroller.dispose();
    if (Get.isRegistered<OtpController>()) {
      Get.delete<OtpController>();
    }
    super.dispose();
  }

  String _displayPhone() {
    final digits = widget.phone.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('0') || digits.isEmpty
        ? digits
        : '0$digits';
    return '${''.tr()} $local'.trim();
  }

  String? _otpValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter the verification code'.tr();
    }
    if (value.length != 4) {
      return 'Please enter the 4-digit code'.tr();
    }
    return null;
  }

  void _onBack() {
    if (widget.forPasswordReset) {
      Get.offAllNamed(
        RoutingManager.loginScr,
        arguments: loginPhoneInput(widget.phone),
      );
      return;
    }
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.forPasswordReset,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.forPasswordReset) {
          _onBack();
        }
      },
      child: Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.30,
                width: MediaQuery.of(context).size.width * 1,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppImage.publicImage),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    spacing: 13,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16),
                      AppBackButton(
                        onTap: _onBack,
                        icon: AppIcon.frame,
                      ),
                      AppTextStyle.cairo2(
                        'Verify your Phone number'.tr(),
                        AppColor.purple_50,
                      ),
                      AppTextStyle.lato4(
                        'Enter the 4-digit OTP sent to :'.tr(
                          namedArgs: {'phone': _displayPhone()},
                        ),
                        AppColor.purple_50,
                        14,
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.018,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AppPositioned(
            top: MediaQuery.of(context).size.height * 0.252,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.04),
                    CustomPinput(
                      controller: verifycontroller,
                      validator: _otpValidator,
                    ),
                    SizedBox(height: 24),
                    Column(
                      spacing: 7,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 3,
                          children: [
                            AppTextStyle.lato4(
                              'Didn\u2019t receive code ?'.tr(),
                              Color(0xFF7F7F7F),
                              14,
                            ),
                            Obx(() {
                              return AppTextStyle.lato4(
                                otpController.timeText,
                                AppColor.secondaryColor_400,
                                14,
                              );
                            }),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            if (otpController.seconds.value == 0) {
                              if (widget.forPasswordReset) {
                                authController.forgotPassword(
                                  widget.phone,
                                  openVerifyScreen: false,
                                );
                              }
                              otpController.startTimer();
                            } else {
                              AppFeedback.error(
                                AppException.local(
                                  'Please Wait The timer to resend the code',
                                ),
                              );
                            }
                          },
                          child: AppTextStyle.lato4(
                            'Resend Code'.tr(),
                            AppColor.secondaryColor_400,
                            14,
                          ),
                        ),
                        SizedBox(height: 24),
                        Obx(() {
                          return otpController.isLoading.value
                              ? SpinKitRing(
                                  color: Color(0xFFE86500),
                                  lineWidth: 4,
                                )
                              : AppElevatedbutton(
                                  backgroundColor: AppColor.green_500,
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      otpController.otp(
                                        widget.phone,
                                        verifycontroller.text,
                                        widget.forPasswordReset ? 0 : 1,
                                        forPasswordReset:
                                            widget.forPasswordReset,
                                      );
                                    }
                                  },
                                  title: 'Verify'.tr(),
                                );
                        }),
                      ],
                    ),
                    SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
