import 'package:flutter/material.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Map<String, dynamic> recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    // Prepare data
    final String name = recipe['name'];
    final List<String> ingredients = recipe['ingredients'] as List<String>;
    final String instructions = recipe['desc']; // We will format this better

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // --- 1. HERO HEADER IMAGE (Placeholder) ---
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
              background: Container(
                color: Colors.orange.shade100,
                child: Center(
                  child: Icon(Icons.restaurant_menu,
                      size: 80, color: Colors.orange.shade400),
                ),
              ),
            ),
          ),

          // --- 2. CONTENT BODY ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ingredients Section
                  const Text(
                    "Ingredients Needed",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8E9), // Light Green
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: ingredients
                          .map((ing) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.circle,
                                        size: 8, color: Colors.green),
                                    const SizedBox(width: 10),
                                    Text(ing,
                                        style: const TextStyle(fontSize: 16)),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Instructions Section
                  const Text(
                    "Instructions",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    instructions,
                    style: const TextStyle(
                        fontSize: 16, height: 1.6, color: Colors.black87),
                  ),

                  const SizedBox(height: 40),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check),
                      label: const Text("Done Cooking"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
