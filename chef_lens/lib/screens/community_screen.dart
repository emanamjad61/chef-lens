import 'package:chef_lens/models/saved_recipe.dart';
import 'package:chef_lens/screens/recipe_detail_screen.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:chef_lens/widgets/recipe_tile.dart';
import 'package:flutter/material.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<CommunityScreen> createState() => CommunityScreenState();
}

class CommunityScreenState extends State<CommunityScreen> {
  List<SavedRecipe>? _recipes;
  String? _errorMessage;
  bool _loading = false;
  final Set<String> _likeBusy = {};

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final data = await widget.api.listCommunityRecipes();
      if (!mounted) return;
      setState(() => _recipes = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not load community recipes.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleLike(SavedRecipe recipe) async {
    if (_likeBusy.contains(recipe.id)) return;
    setState(() => _likeBusy.add(recipe.id));
    try {
      final result = await widget.api.setLike(
        recipe.id,
        liked: !recipe.likedByMe,
      );
      if (!mounted) return;
      setState(() {
        final list = _recipes;
        if (list == null) return;
        final index = list.indexWhere((item) => item.id == recipe.id);
        if (index == -1) return;
        list[index] = list[index].copyWith(
          likeCount: result.likeCount,
          likedByMe: result.likedByMe,
        );
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      // ignore intermittent failures
    } finally {
      if (mounted) setState(() => _likeBusy.remove(recipe.id));
    }
  }

  Future<void> _openDetail(SavedRecipe recipe) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          api: widget.api,
          recipe: recipe,
          isMine: false,
        ),
      ),
    );
    if (changed == true) {
      await refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RefreshIndicator(
      onRefresh: refresh,
      color: colors.ink,
      backgroundColor: colors.surface,
      child: Builder(
        builder: (context) {
          if (_loading && _recipes == null) {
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
          if (_errorMessage != null && _recipes == null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [MessageBanner(message: _errorMessage!)],
            );
          }
          final recipes = _recipes ?? const [];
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
                        onTap: () => _openDetail(recipe),
                        onLikeToggle: () => _toggleLike(recipe),
                        likeBusy: _likeBusy.contains(recipe.id),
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
              const Eyebrow('Shared kitchen'),
              const Spacer(),
              if (count > 0)
                Text(
                  '$count from chefs',
                  style: AppType.eyebrow(colors.inkFaint),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Community',
            style: AppType.display(colors.ink, size: 32, height: 1.05),
          ),
          const SizedBox(height: 8),
          Text(
            'Recipes other chefs are cooking right now.',
            style: AppType.body(colors.inkMuted, size: 14),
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
            'Quiet kitchen here.',
            style: AppType.serif(colors.ink, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first — share a recipe from My Recipes to start the feed.',
            style: AppType.body(colors.inkMuted, size: 14, height: 1.55),
          ),
        ],
      ),
    );
  }
}
