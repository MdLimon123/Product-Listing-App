import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:demo_project/app/core/theme/theme_controller.dart';
import 'package:demo_project/app/features/products/controller/products_controller.dart';
import 'package:demo_project/app/shared/widgets/empty_widget.dart';
import 'package:demo_project/app/shared/widgets/error_widget.dart';
import 'package:demo_project/app/shared/widgets/loading_widget.dart';

import 'favorites_page.dart';
import 'product_detail_page.dart';
import 'widgets/product_card.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductsController>();
    final themeController = Get.find<ThemeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'products'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        actions: [
          // Theme Switcher Button
          Obx(() => IconButton(
                icon: Icon(
                  themeController.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                onPressed: themeController.toggleTheme,
                tooltip: 'dark_mode'.tr,
              )),
          // Favorites Button with Reactive Badge count
          Obx(() {
            final count = controller.favorites.length;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () => Get.to(
                    () => const FavoritesPage(),
                    transition: Transition.rightToLeftWithFade,
                  ),
                  tooltip: 'favorites'.tr,
                ),
                if (count > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: 'search_hint'.tr,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() {
                  if (controller.searchQuery.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.searchController.clear();
                      FocusScope.of(context).unfocus();
                    },
                  );
                }),
                filled: true,
                fillColor: isDark ? Colors.grey[900] : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Category list
          Obx(() {
            if (controller.products.isEmpty) return const SizedBox.shrink();
            final categories = controller.categories;
            return Container(
              height: 50,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Obx(() {
                      final isSelected = controller.selectedCategory.value == category;
                      return ChoiceChip(
                        label: Text(
                          category == 'All' ? 'All' : category.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.grey[300] : Colors.grey[700]),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Theme.of(context).colorScheme.primary,
                        backgroundColor: isDark ? Colors.grey[900] : Colors.grey[200],
                        onSelected: (selected) {
                          if (selected) {
                            controller.selectedCategory.value = category;
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        showCheckmark: false,
                      );
                    }),
                  );
                },
              ),
            );
          }),

          // Products List Grid
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.products.isEmpty) {
                return const LoadingWidget();
              }

              if (controller.hasError.value && controller.products.isEmpty) {
                return AppErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.refreshProducts,
                );
              }

              final displayProducts = controller.paginatedProducts;

              if (controller.filteredProducts.isEmpty) {
                return EmptyWidget(
                  message: controller.searchQuery.isNotEmpty || controller.selectedCategory.value != 'All'
                      ? 'no_data'.tr
                      : 'no_products'.tr,
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshProducts,
                child: GridView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: displayProducts.length,
                  itemBuilder: (context, index) {
                    final product = displayProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        Get.to(
                          () => ProductDetailPage(product: product),
                          transition: Transition.fadeIn,
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),


        ],
      ),
    );
  }
}
