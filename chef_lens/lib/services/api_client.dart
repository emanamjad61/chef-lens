import 'dart:convert';

import 'package:chef_lens/config/app_config.dart';
import 'package:chef_lens/models/app_user.dart';
import 'package:chef_lens/models/auth_session.dart';
import 'package:chef_lens/models/generated_recipe.dart';
import 'package:chef_lens/models/saved_recipe.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? accessToken;

  Future<AuthSession> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final json = await _post('/auth/signup', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
    return AuthSession.fromJson(json);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final json = await _post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return AuthSession.fromJson(json);
  }

  Future<AppUser> me() async {
    final json = await _get('/auth/me');
    return AppUser.fromJson(json);
  }

  Future<List<String>> scanFridge({required String imageBase64}) async {
    final json = await _post('/recipes/scan', {'imageBase64': imageBase64});
    return List<String>.from(json['ingredients'] as List? ?? const []);
  }

  Future<GeneratedRecipe> generateRecipe({
    required List<String> ingredients,
    required List<String> dietaryPreferences,
    required String cuisine,
  }) async {
    final json = await _post('/recipes/generate', {
      'ingredients': ingredients,
      'dietaryPreferences': dietaryPreferences,
      'cuisine': cuisine,
    });
    return GeneratedRecipe.fromJson(json['recipe'] as Map<String, dynamic>);
  }

  Future<SavedRecipe> saveRecipe(
    GeneratedRecipe recipe, {
    bool isPublic = false,
  }) async {
    final body = {...recipe.toJson(), 'isPublic': isPublic};
    final json = await _post('/recipes', body);
    return SavedRecipe.fromJson(json['recipe'] as Map<String, dynamic>);
  }

  Future<List<SavedRecipe>> listMyRecipes() async {
    final json = await _get('/recipes/mine');
    final raw = json['recipes'] as List? ?? const [];
    return raw
        .map((item) => SavedRecipe.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<SavedRecipe>> listCommunityRecipes() async {
    final json = await _get('/recipes/community');
    final raw = json['recipes'] as List? ?? const [];
    return raw
        .map((item) => SavedRecipe.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<SavedRecipe> getRecipe(String id) async {
    final json = await _get('/recipes/$id');
    return SavedRecipe.fromJson(json['recipe'] as Map<String, dynamic>);
  }

  Future<SavedRecipe> updateShare(String id, {required bool isPublic}) async {
    final json = await _patch('/recipes/$id/share', {'isPublic': isPublic});
    return SavedRecipe.fromJson(json['recipe'] as Map<String, dynamic>);
  }

  Future<({int likeCount, bool likedByMe})> setLike(
    String id, {
    required bool liked,
  }) async {
    final json = liked
        ? await _post('/recipes/$id/like', const {})
        : await _delete('/recipes/$id/like');
    return (
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      likedByMe: json['likedByMe'] as bool? ?? false,
    );
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await _client
        .get(_uri(path), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _client
        .post(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 120));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _patch(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _client
        .patch(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    final response = await _client
        .delete(_uri(path), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final detail = data['detail'];
    if (detail is String && detail.isNotEmpty) {
      throw ApiException(detail);
    }
    if (detail is List && detail.isNotEmpty) {
      throw const ApiException('Check the form and try again.');
    }
    throw const ApiException('Something went wrong. Please try again.');
  }
}
