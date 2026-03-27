import 'package:get/get.dart';
import 'package:appdidtask/screens/model/home_model.dart';
import 'package:appdidtask/services/api_service.dart';

class HomeController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var categories = <Category>[].obs;
  var meals = <Meal>[].obs;
  var mealDetail = Rxn<MealDetail>();
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  
  // Cache storage
  Map<String, List<Meal>> _mealCache = {};
  List<Category>? _categoriesCache;
  Map<String, MealDetail> _mealDetailCache = {};

  Future<void> fetchCategories() async {
    try {
      // Return cached categories if available
      if (_categoriesCache != null) {
        categories.assignAll(_categoriesCache!);
        return;
      }
      
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = await _apiService.getCategories();
      final categoryList = data.map((json) => Category.fromJson(json)).toList();
      _categoriesCache = categoryList; // Cache it
      categories.assignAll(categoryList);
    } catch (e) {
      errorMessage.value = 'Error loading categories: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMealsByCategory(String category) async {
    try {
      // Return cached meals if available
      if (_mealCache.containsKey(category)) {
        meals.assignAll(_mealCache[category]!);
        return;
      }
      
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = await _apiService.getMealsByCategory(category);
      final mealList = data.map((json) => Meal.fromJson(json)).toList();
      _mealCache[category] = mealList; // Cache it
      meals.assignAll(mealList);
    } catch (e) {
      errorMessage.value = 'Error loading meals: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMealDetail(String mealId) async {
    try {
      // Return cached meal detail if available
      if (_mealDetailCache.containsKey(mealId)) {
        mealDetail.value = _mealDetailCache[mealId];
        return;
      }
      
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = await _apiService.getMealDetail(mealId);
      if (data != null) {
        final detail = MealDetail.fromJson(data);
        _mealDetailCache[mealId] = detail; // Cache it
        mealDetail.value = detail;
      }
    } catch (e) {
      errorMessage.value = 'Error loading meal detail: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchRandomMeal() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = await _apiService.getRandomMeal();
      if (data != null) {
        mealDetail.value = MealDetail.fromJson(data);
        Get.toNamed('/meal-detail');
      }
    } catch (e) {
      errorMessage.value = 'Error loading random meal: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchMeal(String mealName) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = await _apiService.searchMeal(mealName);
      final mealList = data.map((json) => Meal.fromJson(json)).toList();
      meals.assignAll(mealList);
    } catch (e) {
      errorMessage.value = 'Error searching meals: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void setMealDetail(MealDetail detail) {
    mealDetail.value = detail;
  }
  
  // Clear cache
  void clearCache() {
    _mealCache.clear();
    _categoriesCache = null;
    _mealDetailCache.clear();
  }
}
