import 'package:chef_lens/models/saved_recipe.dart';
import 'package:chef_lens/screens/cook_mode_screen.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:flutter/material.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.api,
    required this.recipe,
    required this.isMine,
  });

  final ApiClient api;
  final SavedRecipe recipe;
  final bool isMine;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late SavedRecipe _recipe;
  bool _likeBusy = false;
  bool _shareBusy = false;
  bool _changed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
  }

  Future<void> _toggleLike() async {
    if (_likeBusy) return;
    setState(() {
      _likeBusy = true;
      _errorMessage = null;
    });
    final desired = !_recipe.likedByMe;
    try {
      final result = await widget.api.setLike(_recipe.id, liked: desired);
      if (!mounted) return;
      setState(() {
        _recipe = _recipe.copyWith(
          likeCount: result.likeCount,
          likedByMe: result.likedByMe,
        );
        _changed = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not update like.');
    } finally {
      if (mounted) setState(() => _likeBusy = false);
    }
  }

  Future<void> _toggleShare() async {
    if (_shareBusy) return;
    setState(() {
      _shareBusy = true;
      _errorMessage = null;
    });
    final desired = !_recipe.isPublic;
    try {
      final updated = await widget.api.updateShare(
        _recipe.id,
        isPublic: desired,
      );
      if (!mounted) return;
      setState(() {
        _recipe = updated;
        _changed = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not update sharing.');
    } finally {
      if (mounted) setState(() => _shareBusy = false);
    }
  }

  void _openCookMode() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CookModeScreen(recipe: _recipe.recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final recipe = _recipe.recipe;
    return Scaffold(
      backgroundColor: colors.paper,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop<bool>(_changed),
        ),
        title: Text(
          'Recipe',
          style: AppType.eyebrow(colors.inkMuted),
        ),
        actions: [
          IconButton(
            onPressed: _likeBusy ? null : _toggleLike,
            icon: Icon(
              _recipe.likedByMe
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: 20,
              color: _recipe.likedByMe ? colors.accent : colors.ink,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          decoration: BoxDecoration(
            color: colors.paper,
            border: Border(top: BorderSide(color: colors.divider)),
          ),
          child: AppButton(
            label: 'Start cooking',
            icon: Icons.arrow_forward_rounded,
            onPressed: recipe.steps.isEmpty ? null : _openCookMode,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(recipe: _recipe),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isMine) ...[
                  _SharePanel(
                    isPublic: _recipe.isPublic,
                    isBusy: _shareBusy,
                    onToggle: _toggleShare,
                  ),
                  const SizedBox(height: 22),
                ],
                if (recipe.description.isNotEmpty) ...[
                  Text(
                    recipe.description,
                    style: AppType.body(colors.ink, size: 16, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                ],
                if (recipe.tags.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: recipe.tags
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: colors.divider),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              tag,
                              style: AppType.eyebrow(
                                colors.inkMuted,
                                size: 10,
                              ),
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 24),
                ],
                const Eyebrow('Ingredients'),
                const SizedBox(height: 12),
                ...recipe.ingredients.map(
                  (item) => _BulletLine(text: item),
                ),
                const SizedBox(height: 30),
                const Eyebrow('Method'),
                const SizedBox(height: 12),
                ...recipe.steps.asMap().entries.map(
                      (entry) => _StepRow(
                        number: entry.key + 1,
                        text: entry.value,
                      ),
                    ),
                if (recipe.tips.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: colors.accent, width: 2),
                      ),
                      color: colors.accentSoft.withValues(alpha: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow("Chef's tip", color: colors.accent),
                        const SizedBox(height: 6),
                        Text(
                          recipe.tips,
                          style: AppType.body(
                            colors.ink,
                            size: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 18),
                  MessageBanner(message: _errorMessage!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.recipe});

  final SavedRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final r = recipe.recipe;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      decoration: BoxDecoration(
        color: colors.surfaceTinted,
        border: Border(
          bottom: BorderSide(color: colors.divider),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Eyebrow(
            r.cuisine.isEmpty ? 'Recipe' : r.cuisine,
            color: colors.accent,
          ),
          const SizedBox(height: 14),
          Text(
            r.title,
            style: AppType.serif(
              colors.ink,
              size: 36,
              weight: FontWeight.w600,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 14,
                color: colors.inkMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'by ${recipe.authorName.isEmpty ? "anonymous" : recipe.authorName}',
                  style: AppType.body(
                    colors.inkMuted,
                    size: 13,
                    weight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 14),
              Icon(
                Icons.favorite_rounded,
                size: 14,
                color: colors.accent,
              ),
              const SizedBox(width: 4),
              Text(
                '${recipe.likeCount}',
                style: AppType.body(
                  colors.ink,
                  size: 13,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.divider),
                bottom: BorderSide(color: colors.divider),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: _HeroStat(
                    label: 'Prep',
                    value: '${r.prepTime}',
                    unit: 'min',
                  ),
                ),
                Container(width: 1, height: 32, color: colors.divider),
                Expanded(
                  child: _HeroStat(
                    label: 'Cook',
                    value: '${r.cookTime}',
                    unit: 'min',
                  ),
                ),
                Container(width: 1, height: 32, color: colors.divider),
                Expanded(
                  child: _HeroStat(
                    label: 'Serves',
                    value: '${r.servings}',
                    unit: '',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Eyebrow(label),
        const SizedBox(height: 4),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: AppType.serif(
                  colors.ink,
                  size: 22,
                  weight: FontWeight.w600,
                ),
              ),
              if (unit.isNotEmpty)
                TextSpan(
                  text: ' $unit',
                  style: AppType.body(
                    colors.inkMuted,
                    size: 13,
                    weight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SharePanel extends StatelessWidget {
  const _SharePanel({
    required this.isPublic,
    required this.isBusy,
    required this.onToggle,
  });

  final bool isPublic;
  final bool isBusy;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.divider),
          bottom: BorderSide(color: colors.divider),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
            color: isPublic ? colors.accent : colors.inkMuted,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPublic ? 'Shared with community' : 'Only you can see this',
                  style: AppType.body(
                    colors.ink,
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  isPublic
                      ? 'Anyone can like or cook this recipe.'
                      : 'Flip on to publish to the marketplace.',
                  style: AppType.body(
                    colors.inkMuted,
                    size: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: isPublic,
            onChanged: isBusy ? null : (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppType.body(colors.ink, size: 15, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Text(
              number.toString().padLeft(2, '0'),
              style: AppType.serif(
                colors.accent,
                size: 22,
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppType.body(colors.ink, size: 15, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
