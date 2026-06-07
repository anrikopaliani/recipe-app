import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  final RecipeService _service = RecipeService();
  late Future<Recipe> _recipeFuture;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _recipeFuture = _service.getRecipeById(widget.recipeId);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: FutureBuilder<Recipe>(
        future: _recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('დეტალების ჩატვირთვა ვერ მოხერხდა'),
            );
          }

          final recipe = snapshot.data!;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(recipe.name),
                  background: Hero(
                    tag: 'recipe-image-${recipe.id}',
                    child: Image.network(
                      recipe.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(label: Text('Cuisine: ${recipe.cuisine}')),
                            Chip(label: Text('Difficulty: ${recipe.difficulty}')),
                            Chip(label: Text('Rating: ${recipe.rating} ⭐')),
                            Chip(label: Text('Calories: ${recipe.caloriesPerServing}')),
                            Chip(label: Text('Servings: ${recipe.servings}')),
                          ],
                        ),

                        _sectionTitle('Ingredients'),
                        ...recipe.ingredients.map(
                          (item) => ListTile(
                            leading: const Icon(
                              Icons.check_circle,
                              color: Colors.orange,
                            ),
                            title: Text(item),
                          ),
                        ),

                        _sectionTitle('Instructions'),
                        ...recipe.instructions.asMap().entries.map(
                          (entry) {
                            final index = entry.key + 1;
                            final instruction = entry.value;

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                child: Text('$index'),
                              ),
                              title: Text(instruction),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}