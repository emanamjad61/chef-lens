import 'package:chef_lens/models/saved_recipe.dart';
import 'package:chef_lens/screens/recipe_detail_screen.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:chef_lens/widgets/recipe_tile.dart';
import 'package:flutter/material.dart';

class MyRecipesScreen extends StatefulWidget {
  const MyRecipesScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<MyRecipesScreen> createState() => MyRecipesScreenState();
}

class MyRecipesScreenState extends State<MyRecipesScreen> {
  late Future<List<SavedRecipe>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.listMyRecipes();
  }

  Future<void> refresh() async {
    setState(() {
      _future = widget.api.listMyRecipes();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RefreshIndicator(
      onRefresh: refresh,
      color: colors.ink,
      backgroundColor: colors.surface,
      child: FutureBuilder<List<SavedRecipe>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.ink),
                ),
              ),
            );
          }
          if (snapshot.hasError) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                MessageBanner(
                  message: snapshot.error is ApiException
                      ? (snapshot.error as ApiException).message
                      : 'Could not load your recipes.',
                ),
              ],
            );
          }
          final recipes = snapshot.data ?? const [];
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(count: recipes.length),
              ),
              if (recipes.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Empty(),
                )
              else
                SliverList.separated(
                  itemCount: recipes.length,
                  separatorBuilder: (_, _) => HairLine(),
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: RecipeTile(
                        recipe: recipe,
                        showAuthor: false,
                        onTap: () => _openDetail(recipe),
                      ),
                    );
                  },
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openDetail(SavedRecipe recipe) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          api: widget.api,
          recipe: recipe,
          isMine: true,
        ),
      ),
    );
    if (changed == true) {
      await refresh();
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Eyebrow('Your library'),
              const Spacer(),
              if (count > 0)
                Text(
                  '$count ${count == 1 ? "recipe" : "recipes"}',
                  style: AppType.eyebrow(colors.inkFaint),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'My Recipes',
            style: AppType.display(colors.ink, size: 32, height: 1.05),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No saved recipes yet.',
            style: AppType.serif(colors.ink, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            'Generate a recipe from the Create tab and tap Save to keep it here.',
            style: AppType.body(colors.inkMuted, size: 14, height: 1.55),
          ),
        ],
      ),
    );
  }
}
