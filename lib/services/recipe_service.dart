import 'package:dio/dio.dart';
import '../models/recipe.dart';

class RecipeService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<Recipe>> getRecipes() async {
    final response = await _dio.get('/recipes');

    final List data = response.data['recipes'];
    return data.map((json) => Recipe.fromJson(json)).toList();
  }

  Future<Recipe> getRecipeById(int id) async {
    final response = await _dio.get('/recipes/$id');

    return Recipe.fromJson(response.data);
  }
}