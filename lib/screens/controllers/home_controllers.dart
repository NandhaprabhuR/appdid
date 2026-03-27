import 'package:appdidtask/screens/model/home_model.dart';
import 'package:appdidtask/services/api_service.dart';

class HomeController {
  final ApiService _apiService = ApiService();

  Future<List<Category>> getCategories() async {
    try {
      final data = await _apiService.getCategories();
      return data.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final data = await _apiService.getMealsByCategory(category);
      return data.map((json) => Meal.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<MealDetail?> getMealDetail(String mealId) async {
    try {
      final data = await _apiService.getMealDetail(mealId);
      if (data != null) {
        return MealDetail.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<MealDetail?> getRandomMeal() async {
    try {
      final data = await _apiService.getRandomMeal();
      if (data != null) {
        return MealDetail.fromJson(data);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Meal>> searchMeal(String mealName) async {
    try {
      final data = await _apiService.searchMeal(mealName);
      return data.map((json) => Meal.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
