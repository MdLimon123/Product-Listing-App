import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:demo_project/app/core/base/base_controller.dart';
import 'package:demo_project/app/core/network/api_endpoints.dart';
import 'package:demo_project/app/core/network/base_api_service.dart';
import 'package:demo_project/app/core/storage/storage_service.dart';
import 'package:demo_project/app/core/utils/logger.dart';
import 'package:demo_project/app/features/products/model/product_model.dart';

class ProductsController extends BaseController {
  final _api = BaseApiService();

  final products = <ProductModel>[].obs;
  final favorites = <ProductModel>[].obs;
  
  // Search and Category filters
  final searchQuery = ''.obs;
  final selectedCategory = 'All'.obs;
  final searchController = TextEditingController();
  
  // Pagination & Scroll
  final currentPage = 1.obs;
  static const int pageSize = 6;
  final scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    loadProducts();
    
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });

    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 150) {
        nextPage();
      }
    });
    
    // Reset page and scroll to top when filters change
    ever(searchQuery, (_) => _resetPagination());
    ever(selectedCategory, (_) => _resetPagination());
  }

  void _resetPagination() {
    currentPage.value = 1;
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> loadProducts() async {
    products.clear();

    final result = await apiCall<List<ProductModel>>(
      () async {
        final data = await _api.get(ApiEndpoints.products);
        final list = data as List;
        return list
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    if (result != null) {
      products.addAll(result);
    }
  }

  Future<void> refreshProducts() => loadProducts();

  // Filtered products list based on search and category
  List<ProductModel> get filteredProducts {
    List<ProductModel> list = products;
    if (selectedCategory.value.isNotEmpty && selectedCategory.value != 'All') {
      list = list.where((p) => p.category == selectedCategory.value).toList();
    }
    if (searchQuery.isNotEmpty) {
      list = list
          .where((p) => p.title.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }
    return list;
  }

  // Paginated product list for infinite scroll
  List<ProductModel> get paginatedProducts {
    final list = filteredProducts;
    final limit = currentPage.value * pageSize;
    return list.sublist(0, limit > list.length ? list.length : limit);
  }

  int get totalPages {
    final len = filteredProducts.length;
    if (len == 0) return 1;
    return (len / pageSize).ceil();
  }

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  // Get categories dynamically
  List<String> get categories {
    final list = products.map((p) => p.category).toSet().toList();
    list.sort();
    return ['All', ...list];
  }

  // Favorites logic
  void loadFavorites() {
    try {
      final storage = StorageService();
      final favoritesJsonList = storage.getFavorites();
      favorites.assignAll(favoritesJsonList
          .map((e) => ProductModel.fromJson(jsonDecode(e) as Map<String, dynamic>))
          .toList());
    } catch (e) {
      AppLogger.error('Failed to load favorites', error: e);
    }
  }

  void toggleFavorite(ProductModel product) {
    final index = favorites.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      favorites.removeAt(index);
      Get.snackbar(
        'removed_favorites'.tr,
        '${product.title} ${'removed_from_favorites_msg'.tr}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    } else {
      favorites.add(product);
      Get.snackbar(
        'added_favorites'.tr,
        '${product.title} ${'added_to_favorites_msg'.tr}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    }
    _saveFavoritesToStorage();
  }

  bool isFavorite(ProductModel product) {
    return favorites.any((p) => p.id == product.id);
  }

  void _saveFavoritesToStorage() {
    final storage = StorageService();
    final favoritesJsonList =
        favorites.map((p) => jsonEncode(p.toJson())).toList();
    storage.saveFavorites(favoritesJsonList);
  }
}
