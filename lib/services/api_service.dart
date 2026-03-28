import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ));
  }

  Future<T> _retryRequest<T>(Future<T> Function() request) async {
    int retries = 3;
    while (retries > 0) {
      try {
        return await request();
      } catch (e) {
        retries--;
        if (retries == 0) rethrow;
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    throw Exception('Request failed after retries');
  }

  Future<List<dynamic>> getCategories() async {
    return _retryRequest(() async {
      final response = await _dio.get('/categories.php');
      if (response.statusCode == 200) {
        return response.data['categories'] ?? [];
      }
      return [];
    });
  }

  Future<List<dynamic>> getMealsByCategory(String category) async {
    return _retryRequest(() async {
      final response = await _dio.get('/filter.php?c=$category');
      if (response.statusCode == 200) {
        return response.data['meals'] ?? [];
      }
      return [];
    });
  }

  Future<Map<String, dynamic>?> getMealDetail(String mealId) async {
    return _retryRequest(() async {
      final response = await _dio.get('/lookup.php?i=$mealId');
      if (response.statusCode == 200) {
        final meals = response.data['meals'];
        if (meals != null && meals.isNotEmpty) {
          return meals[0];
        }
      }
      return null;
    });
  }

  Future<Map<String, dynamic>?> getRandomMeal() async {
    return _retryRequest(() async {
      final response = await _dio.get('/random.php');
      if (response.statusCode == 200) {
        final meals = response.data['meals'];
        if (meals != null && meals.isNotEmpty) {
          return meals[0];
        }
      }
      return null;
    });
  }

  Future<List<dynamic>> searchMeal(String mealName) async {
    return _retryRequest(() async {
      final response = await _dio.get('/search.php?s=$mealName');
      if (response.statusCode == 200) {
        return response.data['meals'] ?? [];
      }
      return [];
    });
  }
}
