import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }

  Future<List<dynamic>> getCategories() async {
    try {
      final response = await _dio.get('/categories.php');
      if (response.statusCode == 200) {
        return response.data['categories'] ?? [];
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getMealsByCategory(String category) async {
    try {
      final response = await _dio.get('/filter.php?c=$category');
      if (response.statusCode == 200) {
        return response.data['meals'] ?? [];
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getMealDetail(String mealId) async {
    try {
      final response = await _dio.get('/lookup.php?i=$mealId');
      if (response.statusCode == 200) {
        final meals = response.data['meals'];
        if (meals != null && meals.isNotEmpty) {
          return meals[0];
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getRandomMeal() async {
    try {
      final response = await _dio.get('/random.php');
      if (response.statusCode == 200) {
        final meals = response.data['meals'];
        if (meals != null && meals.isNotEmpty) {
          return meals[0];
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> searchMeal(String mealName) async {
    try {
      final response = await _dio.get('/search.php?s=$mealName');
      if (response.statusCode == 200) {
        return response.data['meals'] ?? [];
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
