import 'package:chef_lens/models/saved_recipe.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:flutter/material.dart';

/// Magazine-style recipe row. No card chrome — divided rows with a
/// "drop cap" tinted block on the left for visual anchor (no photo needed).
class RecipeTile extends StatelessWidget {
  const RecipeTile({
    super.key,
    required this.recipe,
    required this.onTap,
    this.showAuthor = true,
    this.onLikeToggle,
    this.likeBusy = false,
  });

  final SavedRecipe recipe;
  final VoidCallback onTap;
  final bool showAuthor;
  final VoidCallback? onLikeToggle;
  final bool likeBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final r = recipe.recipe;
    final firstChar = r.title.isEmpty ? '?' : r.title.characters.first;
    final accentBlock = _accentForTitle(r.title, colors);

    final metaItems = <Widget>[
      MetricChip(icon: Icons.schedule_rounded, label: '${r.prepTime + r.cookTime} min'),
      MetricChip(icon: Icons.restaurant_rounded, label: '${r.servings}'),
      if (r.cuisine.isNotEmpty)
        MetricChip(icon: Icons.public_rounded, label: r.cuisine),
    ];

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentBlock,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                firstChar.toUpperCase(),
                style: AppType.serif(
                  colors.paper,
                  size: 36,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Eyebrow(
                        recipe.isPublic ? 'Shared' : 'Private',
                        color: recipe.isPublic ? colors.accent : colors.inkFaint,
                      ),
                      if (showAuthor && recipe.authorName.isNotEmpty) ...[
                        Text(
                          '  ·  ',
                          style: AppType.eyebrow(colors.inkFaint),
                        ),
                        Flexible(
                          child: Text(
                            recipe.authorName,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.eyebrow(colors.inkFaint),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.serif(
                      colors.ink,
                      size: 18,
                      weight: FontWeight.w600,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: metaItems,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _LikeButton(
              count: recipe.likeCount,
              liked: recipe.likedByMe,
              busy: likeBusy,
              onPressed: onLikeToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({
    required this.count,
    required this.liked,
    required this.busy,
    required this.onPressed,
  });

  final int count;
  final bool liked;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disabled = busy || onPressed == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          width: 38,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 18,
                color: liked ? colors.accent : colors.inkMuted,
              ),
              const SizedBox(height: 4),
              Text(
                '$count',
                style: AppType.body(
                  liked ? colors.accent : colors.inkMuted,
                  size: 12,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _accentForTitle(String title, AppPalette colors) {
  // Deterministic per-title hue rotation across a small editorial palette.
  final palette = <Color>[
    colors.ink,
    colors.accent,
    colors.accentInk,
  ];
  if (title.isEmpty) return palette.first;
  var hash = 0;
  for (final code in title.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return palette[hash % palette.length];
}
