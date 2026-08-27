import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/const/app_icon.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/search/search_debouncer.dart';
import 'package:service_provider/features/governmententities/data_layer/models/government_entity_model.dart';
import 'package:service_provider/features/governmententities/data_layer/services/governmententities_service.dart';

class GovernmententitiesController extends GetxController {
  var govEntities = <GovernmentEntityModel>[].obs;
  var isLoading = false.obs;

  final TextEditingController searchController = TextEditingController();
  final SearchDebouncer _searchDebouncer = SearchDebouncer();
  final GovernmententitiesService entityService = GovernmententitiesService();

  @override
  void onInit() {
    super.onInit();
    fetchGovEntities();
  }

  @override
  void onClose() {
    _searchDebouncer.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchGovEntities({String? name}) async {
    isLoading.value = true;
    try {
      var result = await entityService.getGovernmentEntities(name: name);
      govEntities.assignAll(result);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  void searchEntities(String query) {
    _searchDebouncer.run(() {
      if (query.trim().isEmpty) {
        fetchGovEntities();
      } else {
        fetchGovEntities(name: query);
      }
    });
  }

  String mapIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PHONE':
        return AppIcon.call;
      case 'FACEBOOK':
        return AppIcon.facebook;
      case 'INSTAGRAM':
        return AppIcon.instagram;
      default:
        return AppIcon.call;
    }
  }
}
