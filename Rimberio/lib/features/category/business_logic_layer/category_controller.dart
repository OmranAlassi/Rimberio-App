// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/core/search/search_debouncer.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';
import 'package:service_provider/features/category/data_layer/models/category_model.dart';
import 'package:service_provider/features/category/data_layer/models/sub_category_model.dart';
import 'package:service_provider/features/category/data_layer/services/category_service.dart';
import 'package:service_provider/features/serviceproviders/business_logic_layer/providers_controller.dart';
import 'package:service_provider/features/serviceproviders/data_layer/models/providers_model.dart';

class CategoryController extends GetxController {
  final CategoryService category_service = CategoryService();

  final TextEditingController searchController = TextEditingController();
  final TextEditingController subSearchController = TextEditingController();
  final SearchDebouncer _categorySearchDebouncer = SearchDebouncer();

  RxBool isLoading = false.obs;
  RxList<CategoryModel> categories = <CategoryModel>[].obs;
  RxInt selectedCategory = 0.obs;
  RxBool isLoadingSubCategories = false.obs;
  RxBool isLoadingSub = false.obs;
  RxList<SubCategoryModel> subCategories = <SubCategoryModel>[].obs;
  RxInt selectedSubCategoryIndex = (-1).obs;
  final RxInt openedCategoryId = 0.obs;
  final RxString subSearchQuery = ''.obs;
  final RxInt sortMode = 0.obs;
  final RxInt filterStateId = 0.obs;
  final RxInt filterCityId = 0.obs;
  final RxString filterTag = ''.obs;
  final RxInt filtersStamp = 0.obs;
  String _cityNameFilter = '';
  Set<String> _stateCityNames = <String>{};

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  @override
  void onClose() {
    _categorySearchDebouncer.dispose();
    searchController.dispose();
    subSearchController.dispose();
    super.onClose();
  }

  Future<void> loadCategories({String? name}) async {
    isLoading.value = true;
    try {
      categories.value = await category_service.getCategories(name: name);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  void searchCategories(String query) {
    _categorySearchDebouncer.run(() => loadCategories(name: query));
  }

  void navigateBasedOnCategory(CategoryModel category) {
    Get.toNamed(RoutingManager.categoryScreen, arguments: category);
  }

  void openCategory(int categoryId) {
    if (openedCategoryId.value != categoryId) {
      selectedSubCategoryIndex.value = -1;
      subSearchQuery.value = '';
      subSearchController.clear();
      sortMode.value = 0;
      filterStateId.value = 0;
      filterCityId.value = 0;
      filterTag.value = '';
      _cityNameFilter = '';
      _stateCityNames = <String>{};
    }
    openedCategoryId.value = categoryId;
    loadSubCategories(categoryId);
  }

  void searchProvidersInCategory(String query) {
    subSearchQuery.value = query.trim();
  }

  void toggleSort() {
    sortMode.value = (sortMode.value + 1) % 3;
  }

  void selectSubCategory(int index) {
    selectedSubCategoryIndex.value = index;
  }

  void beginCategoryFilterDraft() {
    final providers = _providers;
    providers.draftStateId.value = filterStateId.value;
    providers.draftCityId.value = filterCityId.value;
    providers.draftTag.value = filterTag.value;
    providers.draftCategoryId.value = 0;
    providers.draftSubCategoryId.value = 0;
    if (filterStateId.value > 0) {
      _auth.loadCities(filterStateId.value);
    }
  }

  Future<void> applyCategoryFilters() async {
    final providers = _providers;
    filterStateId.value = providers.draftStateId.value;
    filterCityId.value = providers.draftCityId.value;
    filterTag.value = providers.draftTag.value;
    await _resolveLocation();
    filtersStamp.value++;
    if (Get.isBottomSheetOpen ?? false) {
      Get.back();
    }
  }

  Future<void> resetCategoryFilters() async {
    filterStateId.value = 0;
    filterCityId.value = 0;
    filterTag.value = '';
    _cityNameFilter = '';
    _stateCityNames = <String>{};
    filtersStamp.value++;
    final providers = _providers;
    providers.draftStateId.value = 0;
    providers.draftCityId.value = 0;
    providers.draftTag.value = '';
    _auth.cities.clear();
    if (Get.isBottomSheetOpen ?? false) {
      Get.back();
    }
  }

  List<ProviderModel> visibleProviders() {
    final subIndex = selectedSubCategoryIndex.value;
    final query = subSearchQuery.value;
    final currentSort = sortMode.value;
    final tag = filterTag.value;
    filtersStamp.value;

    final subIds = subCategories.map((item) => item.id).toSet();
    var subCategoryId = 0;
    if (subIndex >= 0 && subIndex < subCategories.length) {
      subCategoryId = subCategories[subIndex].id;
    }

    return _providers.snapshotFiltered(
      categorySubIds: subIds,
      subCategoryId: subCategoryId,
      query: query,
      sortMode: currentSort,
      cityName: _cityNameFilter,
      stateCityNames: _stateCityNames,
      tag: tag,
    );
  }

  ProviderController get _providers {
    if (Get.isRegistered<ProviderController>()) {
      return Get.find<ProviderController>();
    }
    return Get.put(ProviderController());
  }

  AuthController get _auth {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>();
    }
    return Get.put(AuthController());
  }

  Future<void> _resolveLocation() async {
    _cityNameFilter = '';
    _stateCityNames = <String>{};
    if (filterCityId.value > 0) {
      if (_auth.cities.isEmpty && filterStateId.value > 0) {
        await _auth.loadCities(filterStateId.value);
      }
      for (final city in _auth.cities) {
        if (city.cityId == filterCityId.value) {
          _cityNameFilter = city.cityName.toLowerCase().trim();
          break;
        }
      }
    } else if (filterStateId.value > 0) {
      await _auth.loadCities(filterStateId.value);
      _stateCityNames = _auth.cities
          .map((city) => city.cityName.toLowerCase().trim())
          .where((name) => name.isNotEmpty)
          .toSet();
    }
  }

  //-----------------------------------------------------------------------------------------------------

  Future<void> loadSubCategories(int categoryId, {String? name}) async {
    isLoadingSub.value = true;
    isLoadingSubCategories.value = true;
    try {
      subCategories.value = await category_service.getSubCategories(
        categoryId,
        name: name,
      );
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoadingSub.value = false;
      isLoadingSubCategories.value = false;
    }
  }

  void searchSubCategories(int categoryId, String query) {
    _categorySearchDebouncer.run(
      () => loadSubCategories(categoryId, name: query),
    );
  }
}
