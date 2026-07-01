import 'package:chef_lens/models/generated_recipe.dart';

class SavedRecipe {
  final String id;
  final String createdAt;
  final bool isPublic;
  final int likeCount;
  final bool likedByMe;
  final String authorId;
  final String authorName;
  final GeneratedRecipe recipe;

  const SavedRecipe({
    required this.id,
    required this.createdAt,
    required this.isPublic,
    required this.likeCount,
    required this.likedByMe,
    required this.authorId,
    required this.authorName,
    required this.recipe,
  });

  factory SavedRecipe.fromJson(Map<String, dynamic> json) {
    return SavedRecipe(
      id: json['id'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      isPublic: json['isPublic'] as bool? ?? false,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      likedByMe: json['likedByMe'] as bool? ?? false,
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? '',
      recipe: GeneratedRecipe.fromJson(json),
    );
  }

  SavedRecipe copyWith({
    bool? isPublic,
    int? likeCount,
    bool? likedByMe,
  }) {
    return SavedRecipe(
      id: id,
      createdAt: createdAt,
      isPublic: isPublic ?? this.isPublic,
      likeCount: likeCount ?? this.likeCount,
      likedByMe: likedByMe ?? this.likedByMe,
      authorId: authorId,
      authorName: authorName,
      recipe: recipe,
    );
  }
}
