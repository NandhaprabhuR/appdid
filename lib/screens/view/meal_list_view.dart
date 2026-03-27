import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:appdidtask/routes/app_routes.dart';
import 'package:appdidtask/screens/controllers/home_controllers.dart';

class MealListView extends StatelessWidget {
  final String category;

  const MealListView({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    // Fetch meals for the category
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchMealsByCategory(category);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F0),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFE8F5E9)),
          );
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Error: ${controller.errorMessage.value}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchMealsByCategory(category),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }

        if (controller.meals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black, size: 32),
                  onPressed: () => Get.back(),
                ),
                const SizedBox(height: 16),
                const Text('No meals found', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xFFF5F7F0),
              elevation: 0,
              title: Text(
                category,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22),
              ),
              centerTitle: true,
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final meal = controller.meals[index];
                  return GestureDetector(
                    onTap: () async {
                      await controller.fetchMealDetail(meal.idMeal);
                      Get.toNamed(AppRoutes.mealDetail);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              meal.strMealThumb,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, color: Colors.grey),
                                );
                              },
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.grey[300],
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFFE8F5E9),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal.strMeal,
                                  style: const TextStyle(fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Tap to view details',
                                  style: TextStyle(color: Colors.black54, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Color(0xFFE8F5E9)),
                        ],
                      ),
                    ),
                  );
                },
                childCount: controller.meals.length,
              ),
            ),
          ],
        );
      }),
    );
  }
}
