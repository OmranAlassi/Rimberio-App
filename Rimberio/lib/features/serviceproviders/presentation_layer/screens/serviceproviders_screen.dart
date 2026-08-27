import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:service_provider/common/widgets/app_container.dart';
import 'package:service_provider/common/widgets/app_container2.dart';
import 'package:service_provider/common/widgets/app_dropdownbuttonfiled.dart';
import 'package:service_provider/common/widgets/app_positioned.dart';
import 'package:service_provider/common/widgets/app_searchfiled.dart';
import 'package:service_provider/common/widgets/app_shimmer.dart';
import 'package:service_provider/common/widgets/app_showmodalbottomsheet.dart';
import 'package:service_provider/core/const/app_color.dart';
import 'package:service_provider/core/const/app_icon.dart';
import 'package:service_provider/core/const/app_image.dart';
import 'package:service_provider/core/const/app_text_style.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/home/business_logic_layer/home_controller.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/common/widgets/app_back_button.dart';

// ignore: must_be_immutable
class ServiceprovidersScreen extends StatelessWidget {
  ServiceprovidersScreen({super.key});
  final ProviderController providerController = Get.put(ProviderController());
  final CategoryController categoryController = Get.put(CategoryController());
  final AuthController authController = Get.put(AuthController());
  final HomeController homeController = Get.put(HomeController());
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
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
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    spacing: 32,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppBackButton(
                            onTap: () => homeController.backToPreviousTab(),
                          ),
                          AppTextStyle.lato4(
                            'Service Providers'.tr(),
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
            onRefresh: () => providerController.getProviders(),
            top: MediaQuery.of(context).size.height * 0.160,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.04),
                  AppSearchfiled(
                    controller: providerController.searchController,
                    onChanged: (value) {
                      providerController.searchProviders(value);
                    },
                    suffixIcon: SizedBox(
                      width: 82,
                      child: Row(
                        children: [
                          AppShowmodalbottomsheet(
                            height: 481,
                            onPressed: () {
                              providerController.applyFilters();
                            },
                            onReset: () {
                              providerController.resetFilters();
                            },
                            widget3: SizedBox(height: 9),
                            widget: Row(
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: AppTextStyle.lato2(
                                    'Category'.tr(),
                                    Colors.black,
                                  ),
                                ),
                                Expanded(
                                  child: AppTextStyle.lato2(
                                    'Sub Category'.tr(),
                                    Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            //-----------------------------
                            widget2: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Obx(
                                  () => AppDropdownbuttonfiled(
                                    initialValue:
                                        providerController
                                                .draftCategoryId
                                                .value >
                                            0
                                        ? providerController
                                              .draftCategoryId
                                              .value
                                              .toString()
                                        : null,
                                    items: categoryController.categories.map((
                                      item,
                                    ) {
                                      return DropdownMenuItem<String>(
                                        value: item.id.toString(),
                                        child: Text(
                                          item.name.toString(),
                                          style: GoogleFonts.poppins(
                                            color: const Color(0xFF222B18),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            height: 0.18,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                    icon: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Icon(
                                        Icons.keyboard_arrow_down,
                                        color: AppColor.secondaryColor_400,
                                      ),
                                    ),
                                    validator: (_) => null,
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 11,
                                      ),
                                      child: SvgPicture.asset(AppIcon.category),
                                    ),
                                    hintText: 'Category'.tr(),
                                    borderRadius: BorderRadius.circular(4),
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.052,
                                    width:
                                        MediaQuery.of(context).size.width *
                                        0.44,
                                    onChanged: (value) {
                                      if (value == null) return;
                                      providerController.setDraftCategory(
                                        int.parse(value),
                                      );
                                    },
                                  ),
                                ),
                                Obx(() {
                                  final loading = categoryController
                                      .isLoadingSubCategories
                                      .value;

                                  return AbsorbPointer(
                                    absorbing: loading,
                                    child: AppDropdownbuttonfiled(
                                      key: ValueKey(
                                        'subcat_${providerController.draftCategoryId.value}_$loading${categoryController.subCategories.length}',
                                      ),
                                      initialValue:
                                          providerController
                                                  .draftSubCategoryId
                                                  .value >
                                              0
                                          ? providerController
                                                .draftSubCategoryId
                                                .value
                                                .toString()
                                          : null,
                                      items: loading
                                          ? <DropdownMenuItem<String>>[]
                                          : categoryController.subCategories
                                                .map((item) {
                                                  return DropdownMenuItem<
                                                    String
                                                  >(
                                                    value: item.id.toString(),
                                                    child: Text(
                                                      item.name.toString(),
                                                      style:
                                                          GoogleFonts.poppins(
                                                            color: const Color(
                                                              0xFF222B18,
                                                            ),
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            height: 0.18,
                                                          ),
                                                    ),
                                                  );
                                                })
                                                .toList(),
                                      icon: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: loading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Color(0xFFE86500),
                                                    ),
                                              )
                                            : Icon(
                                                Icons.keyboard_arrow_down,
                                                color:
                                                    AppColor.secondaryColor_400,
                                              ),
                                      ),
                                      validator: (_) => null,
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        child: SvgPicture.asset(
                                          AppIcon.category,
                                        ),
                                      ),
                                      hintText: 'Sub Category'.tr(),
                                      borderRadius: BorderRadius.circular(4),
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.052,
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.44,
                                      onTap: () {},
                                      onChanged: (value) {
                                        if (value == null) return;
                                        providerController.setDraftSubCategory(
                                          int.parse(value),
                                        );
                                      },
                                    ),
                                  );
                                }),
                              ],
                            ),
                            widget4: SizedBox(height: 9),
                          ),
                          Obx(() {
                            final active =
                                providerController.sortMode.value != 0;
                            return GestureDetector(
                              onTap: providerController.toggleSort,
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  active
                                      ? AppColor.secondaryColor_400
                                      : const Color(0xFFBFCBE3),
                                  BlendMode.srcIn,
                                ),
                                child: SvgPicture.asset(AppIcon.sort),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  Obx(() {
                    if (providerController.isLoading.value) {
                      return const ShimmerCardList(itemHeight: 129, count: 4);
                    }

                    if (providerController.providersList.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 50),
                          child: AppTextStyle.lato4(
                            "No Providers Found".tr(),
                            AppColor.gray,
                            16,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: providerController.providersList.length,
                      itemBuilder: (context, index) {
                        final provider =
                            providerController.providersList[index];

                        return AppContainer2(
                          image: provider.mainImage.isNotEmpty
                              ? NetworkImage(provider.mainImage)
                              : AssetImage(AppImage.person),
                          widget: AppTextStyle.lato4(
                            provider.providerName,
                            const Color(0xFF2C371F),
                            22,
                          ),
                          widget2: Row(
                            children: [
                              const SizedBox(width: 4),
                              AppTextStyle.lato(
                                '${provider.views}\t${"Views".tr()}',
                                const Color(0XFF717171),
                              ),
                            ],
                          ),
                          widget3: InkWell(
                            onTap: () {
                              providerController.openDetails(provider);
                              Get.toNamed(RoutingManager.providerdetailScr);
                            },
                            child: SvgPicture.asset(
                              AppIcon.angle,
                              height: 38,
                              width: 38,
                            ),
                          ),
                          child: Row(
                            spacing: 4,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: provider.tags.take(3).map((tag) {
                              return AppContainer(
                                height: 20,
                                width: 60,
                                text: '#${tag.tr()}',
                                borderRadius: BorderRadius.circular(2),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    );
                  }),
                  SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
