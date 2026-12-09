import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Trans;

import '../../../../common/widgets/app_back_button.dart';
import '../../../../common/widgets/app_positioned.dart';
import '../../../../common/widgets/app_shimmer.dart';
import '../../../../core/const/app_icon.dart';
import '../../../../core/const/app_image.dart';
import '../../../../core/const/app_text_style.dart';
import '../../../../core/routing/routing_manager.dart';
import '../../business_logic_layer/settings_controller.dart';
import '../widgets/policy_item.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  PrivacyPolicyScreen({super.key});

  final SettingsController controller = Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    spacing: 32,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppBackButton(onTap: () => Get.back()),
                          AppTextStyle.lato4(
                            'Privacy Policy'.tr(),
                            Color(0xFFFBFCFE),
                            24,
                          ),
                          InkWell(
                            onTap: () {
                              Get.toNamed(RoutingManager.notificationScr);
                            },
                            child: SvgPicture.asset(AppIcon.notification),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.068,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AppPositioned(
            onRefresh: () => controller.loadPrivacyPage(),
            top: MediaQuery.of(context).size.height * 0.163,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20),
              color: Colors.white,
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: ShimmerSections(sections: 4),
                  );
                }
                return Column(
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),
                    ...controller.privacyItems.map(
                      (item) => PolicyItem(
                        title: item['title']!,
                        description: item['description']!,
                      ),
                    ),
                    SizedBox(height: 80),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
