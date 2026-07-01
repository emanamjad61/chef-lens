import 'package:chef_lens/models/generated_recipe.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Tracking-uppercase label used as section eyebrow.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppType.eyebrow(color ?? context.colors.inkMuted),
    );
  }
}

/// Wordmark used in the app bar and auth screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = compact ? 17.0 : 22.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: size + 6,
          height: size + 6,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.ink,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            'C',
            style: AppType.serif(
              colors.paper,
              size: size * 0.78,
              weight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'ChefLens',
          style: AppType.serif(
            colors.ink,
            size: compact ? 18 : 22,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Hairline horizontal rule using the divider token.
class HairLine extends StatelessWidget {
  const HairLine({super.key, this.strong = false, this.height = 1});

  final bool strong;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: height,
      color: strong ? colors.dividerStrong : colors.divider,
    );
  }
}

/// Primary call-to-action — filled, ink-on-paper.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 56,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.paper),
                ),
              )
            else
              Text(label.toUpperCase()),
            if (!isLoading && icon != null) ...[
              const SizedBox(width: 10),
              Icon(icon, size: 16),
            ],
          ],
        ),
      ),
    );
  }
}

/// Secondary, outlined variant.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16),
              const SizedBox(width: 10),
            ],
            Text(label.toUpperCase()),
          ],
        ),
      ),
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({
    super.key,
    required this.isDarkMode,
    required this.onPressed,
  });

  final bool isDarkMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      tooltip: isDarkMode ? 'Use light theme' : 'Use dark theme',
      onPressed: onPressed,
      icon: Icon(
        isDarkMode ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
        color: colors.ink,
        size: 20,
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(40, 40),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }
}

/// Inline status / error banner — kept extremely flat.
class MessageBanner extends StatelessWidget {
  const MessageBanner({super.key, required this.message, this.isError = true});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isError ? colors.negative : colors.positive;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 2)),
        color: color.withValues(alpha: 0.05),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppType.body(color, size: 13, weight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small horizontal info chip — icon + value.
class MetricChip extends StatelessWidget {
  const MetricChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.inkMuted),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppType.body(
            colors.ink,
            size: 13,
            weight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// The "generated recipe" preview card on the create screen.
/// Replaces the old bordered card with a flat editorial layout.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onSave,
    required this.isSaving,
    required this.isSaved,
    this.extraHeader,
  });

  final GeneratedRecipe recipe;
  final VoidCallback onSave;
  final bool isSaving;
  final bool isSaved;
  final Widget? extraHeader;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Fresh recipe'),
        const SizedBox(height: 10),
        Text(
          recipe.title,
          style: AppType.serif(colors.ink, size: 28, height: 1.1),
        ),
        if (recipe.description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            recipe.description,
            style: AppType.body(colors.inkMuted, size: 14),
          ),
        ],
        const SizedBox(height: 16),
        _MetricsBand(
          prepTime: recipe.prepTime,
          cookTime: recipe.cookTime,
          servings: recipe.servings,
          cuisine: recipe.cuisine,
        ),
        if (recipe.tags.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: recipe.tags
                .map((tag) => _TagPill(label: tag))
                .toList(growable: false),
          ),
        ],
        const SizedBox(height: 22),
        const Eyebrow('Ingredients'),
        const SizedBox(height: 10),
        ...recipe.ingredients.map((item) => _IngredientLine(text: item)),
        const SizedBox(height: 22),
        const Eyebrow('Steps'),
        const SizedBox(height: 10),
        ...recipe.steps.asMap().entries.map(
              (entry) => _StepLine(number: entry.key + 1, text: entry.value),
            ),
        if (recipe.tips.isNotEmpty) ...[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                  style: AppType.body(colors.ink, size: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        ?extraHeader,
        if (isSaved)
          const MessageBanner(message: 'Recipe saved.', isError: false)
        else
          AppButton(
            label: 'Save recipe',
            icon: Icons.arrow_forward_rounded,
            isLoading: isSaving,
            onPressed: onSave,
          ),
      ],
    );
  }
}

class _MetricsBand extends StatelessWidget {
  const _MetricsBand({
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.cuisine,
  });

  final int prepTime;
  final int cookTime;
  final int servings;
  final String cuisine;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = <(String, String)>[
      ('Total', '${prepTime + cookTime} min'),
      ('Serves', '$servings'),
      if (cuisine.isNotEmpty) ('Style', cuisine),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.divider),
          bottom: BorderSide(color: colors.divider),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(items[i].$1),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$2,
                    style: AppType.serif(
                      colors.ink,
                      size: 18,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (i < items.length - 1)
              Container(width: 1, height: 32, color: colors.divider),
          ],
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: colors.divider),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: AppType.eyebrow(colors.inkMuted, size: 10),
      ),
    );
  }
}

class _IngredientLine extends StatelessWidget {
  const _IngredientLine({required this.text});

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
              style: AppType.body(colors.ink, size: 15, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              number.toString().padLeft(2, '0'),
              style: AppType.serif(
                colors.accent,
                size: 18,
                weight: FontWeight.w600,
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
