// ignore_for_file: deprecated_member_use

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/features/auth/business_logic_layer/auth_controller.dart';
import 'package:service_provider/features/category/business_logic_layer/category_controller.dart';
import 'package:service_provider/features/serviceproviders/data_layer/models/providers_model.dart';
import 'package:service_provider/features/serviceproviders/data_layer/services/providers_services.dart';

class ProviderController extends GetxController {
  final ProviderService providerService = ProviderService();

  final TextEditingController searchController = TextEditingController();

  RxBool isLoading = false.obs;
  final RxList<ProviderModel> allProviders = <ProviderModel>[].obs;
  RxList<ProviderModel> providersList = <ProviderModel>[].obs;

  RxBool isExpanded = false.obs;
  RxInt selectedTab = 0.obs;
  RxInt currentGalleryIndex = 0.obs;
  var selectedProvider = Rxn<ProviderModel>();

  final RxString searchQuery = ''.obs;

  final RxInt selectedCategoryId = 0.obs;
  final RxInt selectedSubCategoryId = 0.obs;
  final RxInt selectedStateId = 0.obs;
  final RxInt selectedCityId = 0.obs;
  final RxString selectedTag = ''.obs;

  final RxInt draftCategoryId = 0.obs;
  final RxInt draftSubCategoryId = 0.obs;
  final RxInt draftStateId = 0.obs;
  final RxInt draftCityId = 0.obs;
  final RxString draftTag = ''.obs;

  /// 0 = API order, 1 = most views first, 2 = least views first
  final RxInt sortMode = 0.obs;

  Set<int> _subCategoryFilterIds = <int>{};
  bool _hasSubCategoryFilter = false;
  String _cityNameFilter = '';
  Set<String> _stateCityNameFilters = <String>{};
  bool _hasLocationFilter = false;

  AuthController get _auth {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>();
    }
    return Get.put(AuthController());
  }

  CategoryController get _categories {
    if (Get.isRegistered<CategoryController>()) {
      return Get.find<CategoryController>();
    }
    return Get.put(CategoryController());
  }

  int get draftFilterCount {
    var count = 0;
    if (draftCategoryId.value > 0) count++;
    if (draftSubCategoryId.value > 0) count++;
    if (draftStateId.value > 0) count++;
    if (draftCityId.value > 0) count++;
    if (draftTag.value.trim().isNotEmpty) count++;
    return count;
  }

  String get applyFiltersTitle {
    final count = draftFilterCount;
    if (count > 0) {
      return '${'Apply Filters'.tr()} ($count)';
    }
    return 'Apply Filters'.tr();
  }

  @override
  void onInit() {
    super.onInit();
    getProviders();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> getProviders() async {
    isLoading.value = true;
    try {
      final data = await providerService.fetchProviders();
      allProviders.assignAll(data);
      searchQuery.value = searchController.text.trim();
      await _syncLookupCaches();
      applyLocalFilters();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  void searchProviders(String query) {
    searchQuery.value = query.trim();
    applyLocalFilters();
  }

  void beginFilterDraft() {
    draftCategoryId.value = selectedCategoryId.value;
    draftSubCategoryId.value = selectedSubCategoryId.value;
    draftStateId.value = selectedStateId.value;
    draftCityId.value = selectedCityId.value;
    draftTag.value = selectedTag.value;
    if (draftCategoryId.value > 0) {
      _categories.loadSubCategories(draftCategoryId.value);
    }
    if (draftStateId.value > 0) {
      _auth.loadCities(draftStateId.value);
    }
  }

  void setDraftCategory(int id) {
    draftCategoryId.value = id;
    draftSubCategoryId.value = 0;
    if (id > 0) {
      _categories.loadSubCategories(id);
    } else {
      _categories.subCategories.clear();
    }
  }

  void setDraftSubCategory(int id) {
    draftSubCategoryId.value = id;
  }

  void setDraftState(int id) {
    draftStateId.value = id;
    draftCityId.value = 0;
    if (id > 0) {
      _auth.loadCities(id);
    } else {
      _auth.cities.clear();
    }
  }

  void setDraftCity(int id) {
    draftCityId.value = id;
  }

  void setDraftTag(String tag) {
    draftTag.value = tag;
  }

  Future<void> applyFilters() async {
    selectedCategoryId.value = draftCategoryId.value;
    selectedSubCategoryId.value = draftSubCategoryId.value;
    selectedStateId.value = draftStateId.value;
    selectedCityId.value = draftCityId.value;
    selectedTag.value = draftTag.value;
    _closeFilterSheet();
    await _syncLookupCaches();
    applyLocalFilters();
  }

  Future<void> resetFilters() async {
    selectedCategoryId.value = 0;
    selectedSubCategoryId.value = 0;
    selectedStateId.value = 0;
    selectedCityId.value = 0;
    selectedTag.value = '';
    draftCategoryId.value = 0;
    draftSubCategoryId.value = 0;
    draftStateId.value = 0;
    draftCityId.value = 0;
    draftTag.value = '';
    _subCategoryFilterIds = <int>{};
    _hasSubCategoryFilter = false;
    _cityNameFilter = '';
    _stateCityNameFilters = <String>{};
    _hasLocationFilter = false;
    _categories.subCategories.clear();
    _auth.cities.clear();
    _closeFilterSheet();
    applyLocalFilters();
  }

  void applyLocalFilters() {
    var list = allProviders.toList();
    final query = searchQuery.value.toLowerCase();

    if (query.isNotEmpty) {
      list = list.where((provider) {
        return _matchesQuery(provider, query);
      }).toList();
    }

    if (_hasSubCategoryFilter) {
      list = list
          .where(
            (provider) =>
                _subCategoryFilterIds.contains(provider.subCategoryId),
          )
          .toList();
    }

    if (_hasLocationFilter) {
      if (_cityNameFilter.isNotEmpty) {
        list = list
            .where((provider) => _matchesCity(provider.address, _cityNameFilter))
            .toList();
      } else {
        list = list
            .where(
              (provider) => _stateCityNameFilters.any(
                (cityName) => _matchesCity(provider.address, cityName),
              ),
            )
            .toList();
      }
    }

    final tag = selectedTag.value.trim().toLowerCase();
    if (tag.isNotEmpty) {
      list = list
          .where(
            (provider) =>
                provider.tags.any((item) => item.toLowerCase().trim() == tag),
          )
          .toList();
    }

    _sortProviders(list);
    providersList.assignAll(list);
  }

  void toggleSort() {
    sortMode.value = (sortMode.value + 1) % 3;
    applyLocalFilters();
  }

  void _sortProviders(List<ProviderModel> list) {
    if (sortMode.value == 0) {
      return;
    }
    list.sort((a, b) {
      final viewsCompare = sortMode.value == 1
          ? b.views.compareTo(a.views)
          : a.views.compareTo(b.views);
      if (viewsCompare != 0) {
        return viewsCompare;
      }
      return a.providerName.toLowerCase().compareTo(
        b.providerName.toLowerCase(),
      );
    });
  }

  ProviderModel? findByShopName(String shopName) {
    for (final provider in allProviders) {
      if (provider.shopName == shopName) {
        return provider;
      }
    }
    return null;
  }

  bool _matchesQuery(ProviderModel provider, String query) {
    if (provider.providerName.toLowerCase().contains(query) ||
        provider.shopName.toLowerCase().contains(query) ||
        provider.description.toLowerCase().contains(query) ||
        provider.address.toLowerCase().contains(query) ||
        provider.subCategoryName.toLowerCase().contains(query)) {
      return true;
    }
    return provider.tags.any((tag) => tag.toLowerCase().contains(query));
  }

  bool _matchesCity(String address, String cityName) {
    final normalizedAddress = _norm(address);
    if (normalizedAddress.isEmpty || cityName.isEmpty) {
      return false;
    }
    return normalizedAddress == cityName ||
        normalizedAddress.contains(cityName) ||
        cityName.contains(normalizedAddress);
  }

  Future<void> _syncLookupCaches() async {
    _subCategoryFilterIds = <int>{};
    _hasSubCategoryFilter = false;
    _cityNameFilter = '';
    _stateCityNameFilters = <String>{};
    _hasLocationFilter = false;

    if (selectedSubCategoryId.value > 0) {
      _subCategoryFilterIds = {selectedSubCategoryId.value};
      _hasSubCategoryFilter = true;
    } else if (selectedCategoryId.value > 0) {
      await _categories.loadSubCategories(selectedCategoryId.value);
      _subCategoryFilterIds = _categories.subCategories
          .map((item) => item.id)
          .toSet();
      _hasSubCategoryFilter = true;
    }

    if (selectedCityId.value > 0) {
      if (_auth.cities.isEmpty && selectedStateId.value > 0) {
        await _auth.loadCities(selectedStateId.value);
      }
      for (final city in _auth.cities) {
        if (city.cityId == selectedCityId.value) {
          _cityNameFilter = _norm(city.cityName);
          break;
        }
      }
      _hasLocationFilter = true;
    } else if (selectedStateId.value > 0) {
      await _auth.loadCities(selectedStateId.value);
      _stateCityNameFilters = _auth.cities
          .map((city) => _norm(city.cityName))
          .where((name) => name.isNotEmpty)
          .toSet();
      _hasLocationFilter = true;
    }
  }

  void _closeFilterSheet() {
    if (Get.isBottomSheetOpen ?? false) {
      Get.back();
    }
  }

  String _norm(String value) => value.toLowerCase().trim();

  List<ProviderModel> snapshotFiltered({
    required Set<int> categorySubIds,
    int subCategoryId = 0,
    String query = '',
    int sortMode = 0,
    String cityName = '',
    Set<String> stateCityNames = const {},
    String tag = '',
  }) {
    var list = allProviders.toList();
    if (subCategoryId > 0) {
      list = list
          .where((provider) => provider.subCategoryId == subCategoryId)
          .toList();
    } else if (categorySubIds.isNotEmpty) {
      list = list
          .where((provider) => categorySubIds.contains(provider.subCategoryId))
          .toList();
    } else {
      return <ProviderModel>[];
    }

    final normalizedQuery = query.toLowerCase().trim();
    if (normalizedQuery.isNotEmpty) {
      list = list
          .where((provider) => _matchesQuery(provider, normalizedQuery))
          .toList();
    }

    if (cityName.isNotEmpty) {
      list = list
          .where((provider) => _matchesCity(provider.address, cityName))
          .toList();
    } else if (stateCityNames.isNotEmpty) {
      list = list
          .where(
            (provider) => stateCityNames.any(
              (name) => _matchesCity(provider.address, name),
            ),
          )
          .toList();
    }

    final normalizedTag = tag.trim().toLowerCase();
    if (normalizedTag.isNotEmpty) {
      list = list
          .where(
            (provider) => provider.tags.any(
              (item) => item.toLowerCase().trim() == normalizedTag,
            ),
          )
          .toList();
    }

    if (sortMode == 1) {
      list.sort((a, b) => b.views.compareTo(a.views));
    } else if (sortMode == 2) {
      list.sort((a, b) => a.views.compareTo(b.views));
    }
    return list;
  }

  void openDetails(ProviderModel provider) {
    selectedProvider.value = provider;
    currentGalleryIndex.value = 0;
  }

  void toggleExpanded() {
    isExpanded.value = !isExpanded.value;
  }
}
