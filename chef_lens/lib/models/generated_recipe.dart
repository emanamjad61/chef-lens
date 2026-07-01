class GeneratedRecipe {
  final String title;
  final String description;
  final int prepTime;
  final int cookTime;
  final int servings;
  final String cuisine;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> steps;
  final String tips;

  const GeneratedRecipe({
    required this.title,
    required this.description,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.cuisine,
    required this.tags,
    required this.ingredients,
    required this.steps,
    required this.tips,
  });

  factory GeneratedRecipe.fromJson(Map<String, dynamic> json) {
    return GeneratedRecipe(
      title: json['title'] as String? ?? 'Untitled Recipe',
      description: json['description'] as String? ?? '',
      prepTime: (json['prepTime'] as num?)?.toInt() ?? 0,
      cookTime: (json['cookTime'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 2,
      cuisine: json['cuisine'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List? ?? []),
      ingredients: List<String>.from(json['ingredients'] as List? ?? []),
      steps: List<String>.from(json['steps'] as List? ?? []),
      tips: json['tips'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'cuisine': cuisine,
      'tags': tags,
      'ingredients': ingredients,
      'steps': steps,
      'tips': tips,
    };
  }
}
