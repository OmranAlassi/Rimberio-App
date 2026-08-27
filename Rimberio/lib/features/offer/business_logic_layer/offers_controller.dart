import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/search/search_debouncer.dart';
import 'package:service_provider/features/offer/data_layer/models/offers_model.dart';
import 'package:service_provider/features/offer/data_layer/services/offers_service.dart';

class OffersController extends GetxController {
  final OffersService offersService = OffersService();
  final TextEditingController searchController = TextEditingController();
  final SearchDebouncer _searchDebouncer = SearchDebouncer();

  RxBool isLoading = false.obs;
  RxList<OfferModel> offers = <OfferModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadOffers();
  }

  @override
  void onClose() {
    _searchDebouncer.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadOffers({String? name}) async {
    isLoading.value = true;
    try {
      offers.value = await offersService.getOffers(name: name);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  void searchOffers(String query) {
    _searchDebouncer.run(() {
      if (query.isEmpty) {
        loadOffers();
      } else {
        loadOffers(name: query);
      }
    });
  }
}
