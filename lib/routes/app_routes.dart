import 'package:get/get.dart';
import 'package:appdidtask/screens/view/login_view.dart';
import 'package:appdidtask/screens/view/home_view.dart';
import 'package:appdidtask/screens/view/meal_list_view.dart';
import 'package:appdidtask/screens/view/meal_detail_view.dart';
import 'package:appdidtask/screens/view/search_view.dart';
import 'package:appdidtask/screens/view/settings_view.dart';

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
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
    ),
    GetPage(
      name: AppRoutes.mealList,
      page: () {
        final category = Get.arguments as String;
        return MealListView(category: category);
      },
    ),
    GetPage(
      name: AppRoutes.mealDetail,
      page: () => const MealDetailView(),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
    ),
  ];
}
