
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/meal_api.dart';
import 'meal_list_screen.dart';
import 'meal_detail_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi mealApi = MealApi();
  late Future<List<Category>> categoriesFuture;

  int selectedIndex = 0;
  bool isLoadingRandom = false;

  @override
  void initState() {
    super.initState();
    categoriesFuture = mealApi.getCategories();
  }

  Future<void> openRandomMeal() async {
    setState(() {
      isLoadingRandom = true;
    });

    try {
      final meal = await mealApi.getRandomMeal();

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(mealId: meal.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load random recipe. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoadingRandom = false;
        });
      }
    }
  }

  Widget categoryCard(Category category) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealListScreen(category: category.name),
          ),
        );
      },
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Image.network(
              category.image,
              height: 110,
              width: 140,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.restaurant, size: 50),
            ),
            const SizedBox(height: 10),
            Text(
              category.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget homeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Discover Delicious Food',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find your favorite recipes',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoadingRandom ? null : openRandomMeal,
              icon: isLoadingRandom
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.shuffle),
              label: Text(
                isLoadingRandom ? 'Finding a recipe...' : 'Random Meal',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 25),
          Column(
            children: [
              const Text(
                'Categories',
                style: TextStyle(
                fontSize: 22, 
                fontWeight: FontWeight.bold,
                
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Column(
            children: [
              FutureBuilder<List<Category>>(
                future: categoriesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
              
                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        const Text('Failed to load categories'),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              categoriesFuture = mealApi.getCategories();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    );
                  }
              
                  final categories = snapshot.data ?? [];
              
                  if (categories.isEmpty) {
                    return const Center(child: Text('No categories found'));
                  }
              
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: categories.map(categoryCard).toList(),
                    
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  /*git status
git add .
git commit -m "Update favorites screen and API service"
git push origin main */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              widget.onThemeChanged(!widget.isDarkMode);
            },
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
          ),
        ],
      ),
      body: selectedIndex == 0
          ? homeContent()
          : selectedIndex == 1
              ? const SearchScreen()
              : selectedIndex == 2
                  ? const FavoritesScreen()
                  : const AboutScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.orange,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
            
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
