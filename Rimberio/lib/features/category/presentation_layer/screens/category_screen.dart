import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/common/widgets/app_container.dart';
import 'package:service_provider/common/widgets/app_container2.dart';
import 'package:service_provider/common/widgets/app_positioned.dart';
import 'package:service_provider/common/widgets/app_searchfiled.dart';
import 'package:service_provider/common/widgets/app_shimmer.dart';
import 'package:service_provider/common/widgets/app_showmodalbottomsheet.dart';
import 'package:service_provider/core/const/app_color.dart';
import 'package:service_provider/core/const/app_icon.dart';
import 'package:service_provider/core/const/app_image.dart';
import 'package:service_provider/core/const/app_text_style.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/category/data_layer/models/category_model.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/features/serviceproviders/data_layer/models/providers_model.dart';
import 'package:service_provider/common/widgets/app_back_button.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final CategoryController categoryController = Get.put(CategoryController());
  final ProviderController providerController = Get.put(ProviderController());
  late final CategoryModel category;

  @override
  void initState() {
    super.initState();
    category = Get.arguments as CategoryModel;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      categoryController.openCategory(category.id);
      if (providerController.allProviders.isEmpty) {
        providerController.getProviders();
      }
    });
  }

  ImageProvider _imageFor(ProviderModel provider) {
    if (provider.mainImage.isNotEmpty) {
      return NetworkImage(provider.mainImage);
    }
    return AssetImage(AppImage.person);
  }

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
                  padding: EdgeInsets.symmetric(horizontal: 13),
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
                            category.name,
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
            onRefresh: () async {
              await Future.wait([
                categoryController.loadSubCategories(category.id),
                providerController.getProviders(),
              ]);
            },
            top: MediaQuery.of(context).size.height * 0.137,
            child: Column(
              spacing: 24,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                AppSearchfiled(
                  controller: categoryController.subSearchController,
                  onChanged: categoryController.searchProvidersInCategory,
                  suffixIcon: SizedBox(
                    width: 82,
                    child: Row(
                      children: [
                        AppShowmodalbottomsheet(
                          height: 378,
                          onOpen: categoryController.beginCategoryFilterDraft,
                          onPressed: () {
                            categoryController.applyCategoryFilters();
                          },
                          onReset: () {
                            categoryController.resetCategoryFilters();
                          },
                        ),
                        Obx(() {
                          final active = categoryController.sortMode.value != 0;
                          return GestureDetector(
                            onTap: categoryController.toggleSort,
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
                  if (categoryController.isLoadingSub.value) {
                    return const ShimmerCircleRow(count: 4, spacing: 8);
                  }
                  final subs = categoryController.subCategories;
                  return SizedBox(
                    height: 89,
                    width: MediaQuery.of(context).size.width,
                    child: ListView.builder(
                      itemCount: subs.length + 1,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final isAll = index == 0;
                        final sub = isAll ? null : subs[index - 1];
                        return Padding(
                          padding: const EdgeInsets.only(left: 13),
                          child: GestureDetector(
                            onTap: () => categoryController.selectSubCategory(
                              isAll ? -1 : index - 1,
                            ),
                            child: Obx(() {
                              final selectedIndex = categoryController
                                  .selectedSubCategoryIndex
                                  .value;
                              final isSelected = isAll
                                  ? selectedIndex < 0
                                  : selectedIndex == index - 1;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      height: 63,
                                      width: 63,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColor.foundationSeconday
                                            : AppColor.foundationTertiary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14.0),
                                        child: isAll
                                            ? SvgPicture.asset(
                                                AppIcon.category,
                                                colorFilter: ColorFilter.mode(
                                                  isSelected
                                                      ? AppColor
                                                            .secondaryColor_400
                                                      : AppColor.gray2,
                                                  BlendMode.srcIn,
                                                ),
                                              )
                                            : SvgPicture.string(
                                                sub!.svgImage,
                                                colorFilter: ColorFilter.mode(
                                                  isSelected
                                                      ? AppColor
                                                            .secondaryColor_400
                                                      : AppColor.gray2,
                                                  BlendMode.srcIn,
                                                ),
                                              ),
                                      ),
                                    ),
                                    AppTextStyle.lato4(
                                      isAll ? 'All'.tr() : sub!.name,
                                      isSelected
                                          ? AppColor.secondaryColor_400
                                          : const Color(0XFFBFCBE3),
                                      14,
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),
                  );
                }),
                Obx(() {
                  final loading =
                      providerController.isLoading.value ||
                      categoryController.isLoadingSub.value;
                  if (loading && providerController.allProviders.isEmpty) {
                    return const ShimmerCardList(itemHeight: 129, count: 4);
                  }

                  final providers = categoryController.visibleProviders();
                  if (providers.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 50),
                        child: AppTextStyle.lato4(
                          'No Providers Found'.tr(),
                          AppColor.gray,
                          16,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: providers.length,
                    itemBuilder: (context, index) {
                      final provider = providers[index];
                      return AppContainer2(
                        image: _imageFor(provider),
                        widget: AppTextStyle.lato4(
                          provider.providerName,
                          const Color(0xFF2C371F),
                          22,
                        ),
                        widget2: AppTextStyle.lato(
                          '${provider.views}\t${'Views'.tr()}',
                          const Color(0XFF717171),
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
        ],
      ),
    );
  }
}
