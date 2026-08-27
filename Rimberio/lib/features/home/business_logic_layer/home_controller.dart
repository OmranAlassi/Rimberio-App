// ignore_for_file: non_constant_identifier_names

import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/features/home/data_layer/models/slider_model.dart';
import 'package:service_provider/features/home/data_layer/models/tags_model.dart';
import 'package:service_provider/features/home/data_layer/services/home_service.dart';

class HomeController extends GetxController {
  final HomeService home_service = HomeService();

  RxInt selectedindex = 0.obs;

  /// Tabs the user came through, so the back arrow returns to the right one
  final List<int> _visitedTabs = <int>[];
  static const int _maxVisitedTabs = 10;

  RxInt currentIndex = 0.obs;
  RxInt selectedCategory = 0.obs;
  RxBool isLoadingSliders = false.obs;
  RxBool isLoadingTags = false.obs;
  RxList<SliderModel> sliders = <SliderModel>[].obs;
  RxList<TagsModel> tags = <TagsModel>[].obs;
  @override
  void onInit() {
    super.onInit();
    loadSliders();
    loadTags();
  }

  void openTab(int index) {
    if (index == selectedindex.value) {
      return;
    }
    _visitedTabs.add(selectedindex.value);
    if (_visitedTabs.length > _maxVisitedTabs) {
      _visitedTabs.removeAt(0);
    }
    selectedindex.value = index;
  }

  bool get canGoBackToPreviousTab => _visitedTabs.isNotEmpty;

  void backToPreviousTab() {
    // The home tab is the fallback when nothing was visited before
    selectedindex.value = _visitedTabs.isEmpty ? 0 : _visitedTabs.removeLast();
  }

  Future<void> loadSliders() async {
    isLoadingSliders.value = true;
    try {
      sliders.value = await home_service.getSliders();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoadingSliders.value = false;
    }
  }

  Future<void> loadTags() async {
    isLoadingTags.value = true;
    try {
      tags.value = await home_service.getTags();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoadingTags.value = false;
    }
  }
}
