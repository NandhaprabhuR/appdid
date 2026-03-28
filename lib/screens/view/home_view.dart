import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:appdidtask/routes/app_routes.dart';
import 'package:appdidtask/screens/controllers/home_controllers.dart';
import 'package:appdidtask/services/local_storage.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late HomeController controller;
  late TextEditingController searchController;
  late RxInt currentIndex;
  late RxBool isSearching;
  late Rx<String> searchQuery;
  late Future<String?> usernameFuture;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    searchController = TextEditingController();
    currentIndex = 0.obs;
    isSearching = false.obs;
    searchQuery = ''.obs;
    usernameFuture = LocalStorage.getUsername();

    // Fetch categories when the view is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      Widget body;

      switch (currentIndex.value) {
        case 0:
          body = _buildHomeView();
          break;
        case 1:
          body = _buildSettingsView();
          break;
        default:
          body = _buildHomeView();
      }

      return Scaffold(
        appBar: AppBar(
          title: Text(
            currentIndex.value == 1 ? 'Settings' : 'Meal App',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: const Color(0xFFF5F7F0),
          automaticallyImplyLeading: false,
        ),
        body: body,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex.value,
          onTap: (index) {
            isSearching.value = false;
            searchController.clear();
            controller.meals.clear();
            currentIndex.value = index;
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHomeView() {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Obx(() {
        if (isSearching.value) {
          return _buildSearchResults();
        } else {
          return _buildCategoriesWithSearch();
        }
      }),
    );
  }

  Widget _buildCategoriesWithSearch() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onTap: () => isSearching.value = true,
                  style: const TextStyle(color: Colors.black, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Search meals...',
                    hintStyle: const TextStyle(color: Colors.black54, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white),
                            onPressed: () {
                              searchController.clear();
                              controller.meals.clear();
                              searchQuery.value = '';
                              isSearching.value = false;
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE8F5E9), width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE8F5E9), width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE8F5E9), width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.white10,
                  ),
                  onChanged: (value) {
                    searchQuery.value = value;
                    if (value.isNotEmpty) {
                      controller.searchMeal(value);
                    } else {
                      controller.meals.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              FloatingActionButton.small(
                heroTag: 'random_meal',
                backgroundColor: Colors.black,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  controller.fetchRandomMeal();
                },
                child: const Icon(Icons.shuffle, color: Colors.white),
              ),
            ],
          ),
        ),
        // Categories Grid
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (controller.errorMessage.isNotEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.black54),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${controller.errorMessage.value}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => controller.fetchCategories(),
                      child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }

            if (controller.categories.isEmpty) {
              return const Center(
                child: Text('No categories found', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: controller.categories.length,
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                return GestureDetector(
                  onTap: () {
                    Get.toNamed(
                      AppRoutes.mealList,
                      arguments: category.strCategory,
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            category.strCategoryThumb,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            cacheWidth: 200,
                            cacheHeight: 200,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.white24,
                                child: const Icon(Icons.image, color: Colors.white54, size: 40),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.white24,
                                child: const Center(
                                  child: SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category.strCategory,
                        style: const TextStyle(fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.black, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Search meals...',
                    hintStyle: const TextStyle(color: Colors.black54, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.black54),
                            onPressed: () {
                              searchController.clear();
                              controller.meals.clear();
                              searchQuery.value = '';
                              isSearching.value = false;
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.black, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.black, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.black, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.white10,
                  ),
                  onChanged: (value) {
                    searchQuery.value = value;
                    if (value.isNotEmpty) {
                      controller.searchMeal(value);
                    } else {
                      controller.meals.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              FloatingActionButton.small(
                heroTag: 'random_meal_search',
                backgroundColor: Colors.black,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  controller.fetchRandomMeal();
                },
                child: const Icon(Icons.shuffle, color: Colors.white),
              ),
            ],
          ),
        ),
        // Search Results
        Expanded(
          child: Obx(() {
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
                    const Icon(Icons.error_outline, size: 64, color: Colors.black54),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${controller.errorMessage.value}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => controller.meals.clear(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Clear', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }

            if (controller.meals.isEmpty) {
              if (searchQuery.value.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search, size: 64, color: Colors.black54),
                      const SizedBox(height: 16),
                      const Text(
                        'Start typing to search for meals',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    ],
                  ),
                );
              } else {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 64, color: Colors.black54),
                      const SizedBox(height: 16),
                      Text(
                        'No results found for "${searchQuery.value}"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.meals.length,
              itemBuilder: (context, index) {
                final meal = controller.meals[index];
                return GestureDetector(
                  onTap: () async {
                    await controller.fetchMealDetail(meal.idMeal);
                    Get.toNamed(AppRoutes.mealDetail);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            meal.strMealThumb,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            cacheWidth: 80,
                            cacheHeight: 80,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.white24,
                                child: const Icon(Icons.image, color: Colors.white54),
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
                                style: const TextStyle(color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap to view details',
                                style: TextStyle(color: Colors.black54,
                                  fontSize: 12,
                                ),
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
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSettingsView() {
    return FutureBuilder<String?>(
      future: usernameFuture,
      builder: (context, snapshot) {
        final username = snapshot.data ?? 'Loading...';

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.person, color: Color(0xFFE8F5E9), size: 40),
                  const SizedBox(width: 20),
                  Text(
                    username,
                    style: const TextStyle(fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    backgroundColor: const Color(0xFFF5F7F0),
                    title: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.black),
                    ),
                    content: const Text(
                      'Are you sure you want to logout?',
                      style: TextStyle(color: Colors.black),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await LocalStorage.logout();
                          Get.offNamed(AppRoutes.login);
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
