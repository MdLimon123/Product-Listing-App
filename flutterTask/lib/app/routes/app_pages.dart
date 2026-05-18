import 'package:get/get.dart';

import 'package:demo_project/app/features/products/binding/products_binding.dart';
import 'package:demo_project/app/features/products/view/products_page.dart';
import 'package:demo_project/app/features/splash/view/splash_page.dart';
import 'package:demo_project/app/routes/app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final pages = <GetPage>[ 
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductsPage(),
      binding: ProductsBinding(),
    ),
  ];
}
