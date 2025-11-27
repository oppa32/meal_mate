import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/food_item.dart';
import 'recipe_detail_screen.dart'; // Import the new screen

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  List<Map<String, dynamic>> _suggestedRecipes = [];
  bool _isLoading = true;

  // UPDATED RECIPE DATA (More detailed instructions for the view)
  final List<Map<String, dynamic>> _allRecipes = [
    {
      'name': 'Vegetable Stir Fry',
      'ingredients': [
        'Vegetable',
        'Carrot',
        'Cabbage',
        'Onion',
        'Oil',
        'Soy Sauce'
      ],
      'desc':
          '1. Wash and chop all vegetables into bite-sized pieces.\n2. Heat oil in a pan over medium heat.\n3. Add onions and sauté until translucent.\n4. Add harder veggies (carrots) first, cook for 3 mins.\n5. Add cabbage and other soft veggies.\n6. Pour soy sauce and stir well. Serve hot.'
    },
    {
      'name': 'Classic Omelette',
      'ingredients': ['Egg', 'Onion', 'Tomato', 'Dairy', 'Salt', 'Pepper'],
      'desc':
          '1. Crack eggs into a bowl and whisk with a splash of milk.\n2. Chop onions and tomatoes finely.\n3. Heat a non-stick pan with butter or oil.\n4. Pour eggs into the pan.\n5. Sprinkle veggies, salt, and pepper.\n6. Fold the omelette when the edges are set. Serve.'
    },
    {
      'name': 'Fresh Fruit Salad',
      'ingredients': ['Fruit', 'Apple', 'Banana', 'Orange', 'Honey'],
      'desc':
          '1. Peel and cube the apples, bananas, and oranges.\n2. Place them in a large bowl.\n3. Drizzle honey over the fruits.\n4. Toss gently to mix.\n5. Chill in the fridge for 10 mins before serving.'
    },
    {
      'name': 'Chicken Adobo',
      'ingredients': [
        'Meat',
        'Chicken',
        'Soy Sauce',
        'Vinegar',
        'Garlic',
        'Bay Leaf'
      ],
      'desc':
          '1. Combine chicken, soy sauce, and garlic in a pot. Marinate for 30 mins.\n2. Add water, vinegar, and bay leaves.\n3. Bring to a boil, then lower heat and simmer for 20-30 mins.\n4. Remove chicken and fry it in a separate pan until brown (optional).\n5. Return chicken to sauce and simmer until thick.'
    },
    {
      'name': 'Fried Rice',
      'ingredients': ['Grains', 'Rice', 'Egg', 'Vegetable', 'Garlic'],
      'desc':
          '1. Heat oil in a wok or large pan.\n2. Sauté minced garlic until golden.\n3. Add cold leftover rice and break up clumps.\n4. Push rice to side, scramble egg in the empty space.\n5. Mix everything, add veggies, and season with salt/soy sauce.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _findRecipes();
  }

  Future<void> _findRecipes() async {
    final items = await DatabaseHelper.instance.getActiveFoodItems();
    List<Map<String, dynamic>> found = [];

    for (var recipe in _allRecipes) {
      List<String> required = recipe['ingredients'];

      // Check if user has ANY of the main ingredients
      for (var userItem in items) {
        if (required.contains(userItem.name) ||
            required.contains(userItem.category)) {
          found.add(recipe);
          break;
        }
      }
    }

    if (mounted) {
      setState(() {
        _suggestedRecipes = found;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Recipe Ideas',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _suggestedRecipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.menu_book, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      const Text("No recipes found.",
                          style: TextStyle(color: Colors.grey)),
                      const Text("Add ingredients to your inventory!",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _suggestedRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = _suggestedRecipes[index];
                    final ingredientsCount =
                        (recipe['ingredients'] as List).length;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          // Navigate to Detail Screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RecipeDetailScreen(recipe: recipe),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Recipe Icon
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.restaurant,
                                    color: Colors.orange, size: 30),
                              ),
                              const SizedBox(width: 16),

                              // Text Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      recipe['name'],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "$ingredientsCount Ingredients • 20-30 mins",
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(Icons.arrow_forward_ios,
                                  size: 16, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
