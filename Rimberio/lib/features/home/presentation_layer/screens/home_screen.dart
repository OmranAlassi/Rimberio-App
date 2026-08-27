// ignore_for_file: deprecated_member_use
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart' hide Trans;
import 'package:google_fonts/google_fonts.dart';
import 'package:service_provider/common/widgets/app_container3.dart';
import 'package:service_provider/common/widgets/app_dropdownbuttonfiled.dart';
import 'package:service_provider/common/widgets/app_positioned.dart';
import 'package:service_provider/common/widgets/app_searchfiled.dart';
import 'package:service_provider/common/widgets/app_shimmer.dart';
import 'package:service_provider/common/widgets/app_showmodalbottomsheet.dart';
import 'package:service_provider/common/widgets/app_url_launcher.dart';
import 'package:service_provider/common/widgets/app_user_avatar.dart';
import 'package:service_provider/core/const/app_color.dart';
import 'package:service_provider/core/const/app_icon.dart';
import 'package:service_provider/core/const/app_image.dart';
import 'package:service_provider/core/const/app_text_style.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/governmententities/business_logic_layer/governmententities_controller.dart';
import 'package:service_provider/features/home/business_logic_layer/home_controller.dart';
import 'package:service_provider/common/widgets/app_container.dart';
import 'package:service_provider/features/offer/business_logic_layer/offers_controller.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/features/Settings/business_logic_layer/settings_controller.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

// ignore: must_be_immutable
class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final CarouselSliderController _controller = CarouselSliderController();
  final HomeController homeController = Get.put(HomeController());
  final CategoryController categoryController = Get.put(CategoryController());
  final GovernmententitiesController govController = Get.put(
    GovernmententitiesController(),
  );
  final AuthController authController = Get.put(AuthController());
  final OffersController offersController = Get.put(OffersController());
  final ProviderController providerController = Get.put(ProviderController());
  final SettingsController settingsController = Get.put(SettingsController());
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
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    spacing: 32,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(() {
                            return CircleAvatar(
                              key: ValueKey(
                                settingsController.imageFile.value?.path ??
                                    authController.avatarUrl,
                              ),
                              radius: 24.5,
                              backgroundColor: Colors.white,
                              backgroundImage: appUserAvatarImage(
                                localFile: settingsController.imageFile.value,
                                imageUrl: authController.avatarUrl,
                              ),
                            );
                          }),
                          const SizedBox(width: 11),
                          Obx(() {
                            final user = authController.currentUser.value;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  user != null
                                      ? "${user.first_name} ${user.last_name}"
                                      : "Guest User".tr(),
                                  style: GoogleFonts.lato(
                                    color: const Color(0XFFEAF0FC),
                                    fontSize: 16,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user != null
                                      ? "${user.cityName}, ${user.stateName}"
                                      : "Location not set".tr(),
                                  style: GoogleFonts.lato(
                                    color: const Color(0XFFEAF0FC),
                                    fontSize: 12,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            );
                          }),
                          Spacer(flex: 16),
                          InkWell(
                            onTap: () {
                              Get.toNamed(RoutingManager.notificationScr);
                            },
                            child: SvgPicture.asset(AppIcon.notification),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.035,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AppPositioned(
            onRefresh: () async {
              authController.loadUserData();
              await Future.wait([
                homeController.loadSliders(),
                homeController.loadTags(),
                categoryController.loadCategories(),
                govController.fetchGovEntities(),
                offersController.loadOffers(),
                providerController.getProviders(),
              ]);
            },
            top: MediaQuery.of(context).size.height * 0.157,
            child: Form(
              key: formKey,
              child: Column(
                spacing: 24,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 8),
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.lato(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(
                            text: 'Lets Find The\t'.tr(),
                            style: TextStyle(color: Color(0xFF010A1C)),
                          ),
                          TextSpan(
                            text: 'Perfect\t'.tr(),
                            style: TextStyle(color: Color(0xFFFF8C33)),
                          ),
                          TextSpan(
                            text: 'Service\t'.tr(),
                            style: TextStyle(color: Color(0xFFFF8C33)),
                          ),
                          TextSpan(
                            text: 'Expert'.tr(),
                            style: TextStyle(color: Color(0xFF010A1C)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSearchfiled(
                    controller: providerController.searchController,
                    onChanged: (value) {
                      providerController.searchProviders(value);
                    },
                    suffixIcon: AppShowmodalbottomsheet(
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
                                  providerController.draftCategoryId.value > 0
                                  ? providerController.draftCategoryId.value
                                        .toString()
                                  : null,
                              items: categoryController.categories.map((item) {
                                return DropdownMenuItem<String>(
                                  value: item.id.toString(),
                                  child: Text(
                                    item.name,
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
                              hintText: 'None'.tr(),
                              borderRadius: BorderRadius.circular(4),
                              height:
                                  MediaQuery.of(context).size.height * 0.052,
                              width: MediaQuery.of(context).size.width * 0.44,
                              onChanged: (value) {
                                if (value == null) return;
                                providerController.setDraftCategory(
                                  int.parse(value),
                                );
                              },
                            ),
                          ),
                          Obx(() {
                            final loading =
                                categoryController.isLoadingSubCategories.value;
                            return AbsorbPointer(
                              absorbing: loading,
                              child: AppDropdownbuttonfiled(
                                key: ValueKey(
                                  'home_subcat_${providerController.draftCategoryId.value}_${loading}_${categoryController.subCategories.length}',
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
                                    : categoryController.subCategories.map((
                                        item,
                                      ) {
                                        return DropdownMenuItem<String>(
                                          value: item.id.toString(),
                                          child: Text(
                                            item.name,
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
                                  child: loading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFFE86500),
                                          ),
                                        )
                                      : Icon(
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
                                hintText: 'None'.tr(),
                                borderRadius: BorderRadius.circular(4),
                                height:
                                    MediaQuery.of(context).size.height * 0.052,
                                width: MediaQuery.of(context).size.width * 0.44,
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
                  ),
                  Obx(() {
                    if (homeController.isLoadingSliders.value) {
                      return const ShimmerBanner();
                    }

                    if (homeController.sliders.isEmpty) {
                      return Image.asset(AppImage.per1, fit: BoxFit.cover);
                    }

                    return Column(
                      spacing: 24,
                      children: [
                        CarouselSlider(
                          carouselController: _controller,
                          items: homeController.sliders.map((slider) {
                            return Image.network(
                              slider.image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              cacheWidth:
                                  (MediaQuery.of(context).size.width *
                                          MediaQuery.of(
                                            context,
                                          ).devicePixelRatio)
                                      .round(),
                              errorBuilder: (_, __, ___) => Image.asset(
                                AppImage.per1,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            );
                          }).toList(),
                          options: CarouselOptions(
                            height: 160.25,
                            viewportFraction: 0.95,
                            padEnds: false,
                            enableInfiniteScroll: false,
                            onPageChanged: (index, reason) {
                              // Deferred, the carousel reports a page change
                              // while it is still being laid out
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!homeController.isClosed) {
                                  homeController.currentIndex.value = index;
                                }
                              });
                            },
                          ),
                        ),
                        Obx(
                          () => AnimatedSmoothIndicator(
                            activeIndex: homeController.currentIndex.value,
                            count: homeController.sliders.length,
                            effect: CustomizableEffect(
                              activeDotDecoration: DotDecoration(
                                width: 30,
                                height: 9,
                                color: Color(0xFFFF9F54),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              dotDecoration: DotDecoration(
                                width: 11,
                                height: 10,
                                color: const Color(0XFFE1EAFB),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              spacing: 4,
                            ),
                            onDotClicked: (index) {
                              _controller.animateToPage(index);
                            },
                          ),
                        ),
                      ],
                    );
                  }),

                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 12, right: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppTextStyle.lato4(
                              'Categories'.tr(),
                              Color(0XFF2C371F),
                              22,
                            ),
                            InkWell(
                              onTap: () {
                                Get.toNamed(RoutingManager.allCategoryScr);
                              },
                              child: AppTextStyle.roboto1(
                                'Show All'.tr(),
                                AppColor.secondaryColor_400,
                                15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Obx(() {
                        if (categoryController.isLoading.value) {
                          return const ShimmerCircleRow();
                        }
                        return SizedBox(
                          height: 109,
                          width: double.infinity,
                          child: ListView.builder(
                            itemCount: categoryController.categories.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              var category =
                                  categoryController.categories[index];
                              return Obx(() {
                                return Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 63,
                                        width: 63,
                                        margin: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color:
                                              categoryController
                                                      .selectedCategory
                                                      .value ==
                                                  index
                                              ? AppColor.foundationSeconday
                                              : AppColor.foundationTertiary,
                                          borderRadius: BorderRadius.circular(
                                            29.5,
                                          ),
                                        ),
                                        child: InkWell(
                                          onTap: () {
                                            categoryController
                                                    .selectedCategory
                                                    .value =
                                                index;
                                            categoryController
                                                .navigateBasedOnCategory(
                                                  category,
                                                );
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            child: SvgPicture.string(
                                              category.svgImage,
                                              color:
                                                  categoryController
                                                          .selectedCategory
                                                          .value ==
                                                      index
                                                  ? AppColor.secondaryColor_400
                                                  : AppColor.gray2,
                                            ),
                                          ),
                                        ),
                                      ),
                                      AppTextStyle.lato4(
                                        category.name,
                                        categoryController
                                                    .selectedCategory
                                                    .value ==
                                                index
                                            ? AppColor.secondaryColor_400
                                            : Color(0XFFBFCBE3),
                                        14,
                                      ),
                                    ],
                                  ),
                                );
                              });
                            },
                          ),
                        );
                      }),
                      SizedBox(height: 16),
                      Obx(() {
                        return govController.isLoading.value
                            ? const ShimmerCardRow(
                                itemWidth: 174,
                                itemHeight: 64,
                                count: 3,
                              )
                            : SizedBox(
                                height: 84,
                                width: MediaQuery.of(context).size.width,
                                child: ListView.builder(
                                  itemCount: govController.govEntities.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context, index) {
                                    final entity =
                                        govController.govEntities[index];
                                    //----------------------------------------
                                    return InkWell(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          useRootNavigator: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) {
                                            return Container(
                                              height: 219,
                                              width: MediaQuery.of(
                                                context,
                                              ).size.width,
                                              decoration: BoxDecoration(
                                                color: Color(0xFFFFFFFF),
                                                borderRadius: BorderRadius.only(
                                                  topRight: Radius.circular(40),
                                                  topLeft: Radius.circular(40),
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                    ),
                                                child: Column(
                                                  spacing: 5,
                                                  children: [
                                                    SizedBox(height: 15),
                                                    Row(
                                                      spacing: 5,
                                                      children: [
                                                        Spacer(),
                                                        SvgPicture.string(
                                                          entity.svgImage,
                                                          width: 28,
                                                          height: 28,
                                                          colorFilter:
                                                              const ColorFilter.mode(
                                                                Color(
                                                                  0XFF7E8872,
                                                                ),
                                                                BlendMode.srcIn,
                                                              ),
                                                        ),
                                                        AppTextStyle.lato4(
                                                          entity.name.tr(),
                                                          Color(0xFF000000),
                                                          22,
                                                        ),
                                                        Spacer(),
                                                        IconButton(
                                                          onPressed: () =>
                                                              Get.back(),
                                                          icon: Icon(
                                                            Icons.close,
                                                            size: 30,
                                                            color: Color(
                                                              0XFFB0B0B0,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 16),
                                                    Wrap(
                                                      spacing: 10,
                                                      alignment:
                                                          WrapAlignment.center,
                                                      children: entity.socialLinks.map((
                                                        link,
                                                      ) {
                                                        return AppContainer3(
                                                          width: 104,
                                                          text: link.typeLabel
                                                              .tr(),
                                                          text2: govController
                                                              .mapIcon(
                                                                link.typeCaseName,
                                                              ),
                                                          onTap: () {
                                                            AppUrlLauncher.launchStaticUrl(
                                                              link.value,
                                                              link.typeCaseName,
                                                            );
                                                          },
                                                        );
                                                      }).toList(),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Container(
                                        margin: EdgeInsets.all(12),
                                        height: 64,
                                        width: 174,
                                        decoration: BoxDecoration(
                                          color: AppColor.green_500,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: SvgPicture.string(
                                                entity.svgImage,
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                      Color(0xFFE6E8EE),
                                                      BlendMode.srcIn,
                                                    ),
                                              ),
                                            ),
                                            AppTextStyle.lato4(
                                              entity.name.tr(),
                                              Color(0xFFE6E8EE),
                                              12,
                                            ),
                                            SvgPicture.asset(
                                              AppIcon.circlephone,
                                              width: 18,
                                              height: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                      }),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 12, right: 12),
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.lato(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Best\t'.tr(),
                                    style: TextStyle(color: Color(0xFF010A1C)),
                                  ),
                                  TextSpan(
                                    text: 'Offers\t'.tr(),
                                    style: TextStyle(color: Color(0xFFFF8C33)),
                                  ),
                                  TextSpan(
                                    text: 'just for you\t'.tr(),
                                    style: TextStyle(color: Color(0xFF010A1C)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Obx(() {
                        if (offersController.isLoading.value) {
                          return const ShimmerCardRow(
                            itemWidth: 143,
                            itemHeight: 162,
                            radius: 4,
                          );
                        }
                        if (offersController.offers.isEmpty) {
                          return Center(
                            child: AppTextStyle.lato4(
                              'No Offers Available'.tr(),
                              AppColor.gray,
                              16,
                            ),
                          );
                        }
                        return SizedBox(
                          height: 162.25,
                          child: ListView.builder(
                            itemCount: offersController.offers.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              final offer = offersController.offers[index];
                              return InkWell(
                                onTap: () {
                                  final targetProvider = providerController
                                      .findByShopName(offer.shopName);
                                  if (targetProvider == null) {
                                    return;
                                  }
                                  providerController.openDetails(
                                    targetProvider,
                                  );
                                  Get.toNamed(RoutingManager.providerdetailScr);
                                },
                                child: Container(
                                  height: 162,
                                  width: 143,
                                  margin: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: offer.imageUrl.isNotEmpty
                                          ? NetworkImage(offer.imageUrl)
                                          : AssetImage(AppImage.far)
                                                as ImageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                    color: const Color(0XFFFFFFFF),
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 7,
                                        offset: const Offset(1, 1),
                                        color: const Color(
                                          0XFF000000,
                                        ).withOpacity(0.25),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                      SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(left: 12, right: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppTextStyle.lato4(
                              'Service Provider'.tr(),
                              Color(0XFF2C371F),
                              22,
                            ),
                            InkWell(
                              //-============================
                              onTap: () {
                                homeController.openTab(2);
                              },
                              child: AppTextStyle.roboto1(
                                'Show All'.tr(),
                                AppColor.secondaryColor_400,
                                15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Obx(() {
                        if (providerController.isLoading.value) {
                          return const ShimmerCardRow(
                            itemWidth: 181,
                            itemHeight: 248,
                            count: 2,
                          );
                        }
                        if (providerController.providersList.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 24, bottom: 12),
                            child: Center(
                              child: AppTextStyle.lato4(
                                'No Providers Found'.tr(),
                                AppColor.gray,
                                16,
                              ),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 255,
                          width: MediaQuery.of(context).size.width,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: providerController.providersList.length,
                            itemBuilder: (context, index) {
                              final provider =
                                  providerController.providersList[index];

                              return Container(
                                height: 248,
                                width: 181,
                                margin: const EdgeInsets.all(12),
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: const Color(0XFFFBFCFE),
                                  borderRadius: BorderRadius.circular(8),
                                  border: BoxBorder.all(
                                    width: 1,
                                    color: const Color(0xFFDBE5FA),
                                  ),
                                ),
                                child: Column(
                                  spacing: 6,
                                  children: [
                                    Image.network(
                                      provider.mainImage,
                                      height: 120,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      cacheWidth:
                                          (181 *
                                                  MediaQuery.of(
                                                    context,
                                                  ).devicePixelRatio)
                                              .round(),
                                      errorBuilder: (_, __, ___) => Image.asset(
                                        AppImage.person,
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Spacer(),
                                        AppTextStyle.lato2(
                                          provider.providerName,
                                          const Color(0xFF2C371F),
                                        ),
                                        const Spacer(flex: 5),
                                        InkWell(
                                          onTap: () {
                                            providerController.openDetails(
                                              provider,
                                            );
                                            Get.toNamed(
                                              RoutingManager.providerdetailScr,
                                            );
                                          },
                                          child: SvgPicture.asset(
                                            AppIcon.angle,
                                          ),
                                        ),
                                        const Spacer(),
                                      ],
                                    ),

                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Spacer(),
                                        SvgPicture.asset(
                                          AppIcon.eye,
                                          width: 14,
                                        ),
                                        SizedBox(width: 6),
                                        AppTextStyle.lato(
                                          "${provider.views} ${'Views'.tr()}",
                                          const Color(0XFF717171),
                                        ),
                                        Spacer(flex: 4),
                                      ],
                                    ),

                                    Padding(
                                      padding: const EdgeInsets.all(3),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: provider.tags.take(3).map((
                                          tag,
                                        ) {
                                          return AppContainer(
                                            height: 20,
                                            width: 60,
                                            text: '#${tag.tr()}',
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ),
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
