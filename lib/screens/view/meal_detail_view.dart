import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:url_launcher/url_launcher.dart';
import 'package:appdidtask/screens/controllers/home_controllers.dart';

class MealDetailView extends StatelessWidget {
  const MealDetailView({super.key});

  void _shareMeal() {
    final controller = Get.find<HomeController>();
    final mealDetail = controller.mealDetail.value;
    
    if (mealDetail == null) return;
    
    final message =
        'Check out this meal: ${mealDetail.strMeal}\n\n${mealDetail.strInstructions}\n\nCategory: ${mealDetail.strCategory}\nArea: ${mealDetail.strArea}';
    share_plus.Share.share(message, subject: mealDetail.strMeal);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meal Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: _shareMeal,
          ),
        ],
      ),
      body: Obx(() {
        final mealDetail = controller.mealDetail.value;

        if (mealDetail == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  mealDetail.strMealThumb,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                mealDetail.strMeal,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFFE63946),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE63946),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      mealDetail.strCategory,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE63946),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      mealDetail.strArea,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Ingredients',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFE63946),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(
                mealDetail.ingredients.length,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '• ${mealDetail.ingredients[index]} - ${mealDetail.measures[index]}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Instructions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFE63946),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(mealDetail.strInstructions),
              const SizedBox(height: 16),
              if (mealDetail.strYoutube.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE63946),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.video_library),
                      label: const Text('Watch on YouTube'),
                      onPressed: () async {
                        final url = mealDetail.strYoutube;
                        try {
                          await launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          );
                        } catch (e) {
                          Get.snackbar(
                            'Error',
                            'Could not open YouTube link',
                            backgroundColor: const Color(0xFFE63946),
                            colorText: Colors.white,
                          );
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
