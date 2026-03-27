import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:appdidtask/screens/view/login_view.dart';
import 'package:appdidtask/screens/view/home_view.dart';
import 'package:appdidtask/screens/view/meal_list_view.dart';
import 'package:appdidtask/screens/view/meal_detail_view.dart';
import 'package:appdidtask/screens/view/search_view.dart';
import 'package:appdidtask/screens/view/settings_view.dart';
import 'package:appdidtask/routes/app_bindings.dart';

class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String mealList = '/meal-list';
  static const String mealDetail = '/meal-detail';
  static const String search = '/search';
  static const String settings = '/settings';
}

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.mealList,
      page: () {
        final category = Get.arguments as String;
        return MealListView(category: category);
      },
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.mealDetail,
      page: () => const MealDetailView(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
