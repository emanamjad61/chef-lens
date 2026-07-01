import 'package:chef_lens/models/app_user.dart';
import 'package:chef_lens/models/generated_recipe.dart';
import 'package:chef_lens/screens/pantry_scanner_screen.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:flutter/material.dart';

class RecipeCreationScreen extends StatefulWidget {
  const RecipeCreationScreen({
    super.key,
    required this.api,
    required this.user,
    this.onRecipeSaved,
  });

  final ApiClient api;
  final AppUser user;
  final VoidCallback? onRecipeSaved;

  @override
  State<RecipeCreationScreen> createState() => _RecipeCreationScreenState();
}

class _RecipeCreationScreenState extends State<RecipeCreationScreen> {
  final _ingredientsController = TextEditingController();

  final _dietaryOptions = const [
    'Vegetarian',
    'Vegan',
    'High protein',
    'Low carb',
    'Gluten free',
    'Dairy free',
  ];

  final _cuisineOptions = const [
    'Any',
    'Italian',
    'Asian',
    'Mexican',
    'Indian',
    'Mediterranean',
  ];

  final Set<String> _selectedDietary = {};
  String _selectedCuisine = 'Any';
  GeneratedRecipe? _recipe;
  bool _isGenerating = false;
  bool _isSaving = false;
  bool _isSaved = false;
  bool _shareWithCommunity = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ingredientsController.addListener(_onChange);
  }

  @override
  void dispose() {
    _ingredientsController
      ..removeListener(_onChange)
      ..dispose();
    super.dispose();
  }

  void _onChange() => setState(() {});

  Future<void> _openScanner() async {
    final result = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) => PantryScannerScreen(api: widget.api),
      ),
    );
    if (result == null || result.isEmpty) return;
    final existing = _splitIngredients(_ingredientsController.text);
    final merged = <String>{...existing, ...result};
    _ingredientsController.text = merged.join(', ');
    _ingredientsController.selection = TextSelection.fromPosition(
      TextPosition(offset: _ingredientsController.text.length),
    );
    if (!mounted) return;
    setState(() {
      _recipe = null;
      _isSaved = false;
      _errorMessage = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${result.length} detected ingredients.')),
    );
  }

  Future<void> _generateRecipe() async {
    final ingredients = _splitIngredients(_ingredientsController.text);
    if (ingredients.isEmpty) {
      setState(() => _errorMessage = 'Add at least one ingredient.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isGenerating = true;
      _isSaved = false;
      _recipe = null;
      _errorMessage = null;
    });
    try {
      final recipe = await widget.api.generateRecipe(
        ingredients: ingredients,
        dietaryPreferences: _selectedDietary.toList(),
        cuisine: _selectedCuisine == 'Any' ? '' : _selectedCuisine,
      );
      if (!mounted) return;
      setState(() => _recipe = recipe);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not generate a recipe.');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _saveRecipe() async {
    final recipe = _recipe;
    if (recipe == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.api.saveRecipe(recipe, isPublic: _shareWithCommunity);
      if (!mounted) return;
      setState(() => _isSaved = true);
      widget.onRecipeSaved?.call();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not save the recipe.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: _buildContent(context),
          ),
        ),
        _bottomAction(context),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final colors = context.colors;
    final firstName = _firstName();
    final ingredientCount =
        _splitIngredients(_ingredientsController.text).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow("Good day, $firstName", color: colors.accent),
        const SizedBox(height: 12),
        Text(
          "What's on the menu today?",
          style: AppType.display(colors.ink, size: 34, height: 1.05),
        ),
        const SizedBox(height: 22),
        _ScanCta(onPressed: _isGenerating ? null : _openScanner),
        const SizedBox(height: 28),
        Row(
          children: [
            const Eyebrow('Ingredients'),
            const Spacer(),
            Text(
              ingredientCount == 0
                  ? 'None yet'
                  : '$ingredientCount ${ingredientCount == 1 ? 'item' : 'items'}',
              style: AppType.eyebrow(
                ingredientCount == 0 ? colors.inkFaint : colors.accent,
              ),
            ),
          ],
        ),
        TextField(
          controller: _ingredientsController,
          minLines: 3,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          style: AppType.body(colors.ink, size: 15, height: 1.55),
          decoration: const InputDecoration(
            hintText: 'chicken, jasmine rice, lentils…',
          ),
        ),
        const SizedBox(height: 26),
        const Eyebrow('Dietary'),
        const SizedBox(height: 10),
        _ChipRow(
          options: _dietaryOptions,
          isSelected: _selectedDietary.contains,
          onTap: (option) => setState(() {
            if (_selectedDietary.contains(option)) {
              _selectedDietary.remove(option);
            } else {
              _selectedDietary.add(option);
            }
          }),
        ),
        const SizedBox(height: 26),
        const Eyebrow('Cuisine'),
        const SizedBox(height: 10),
        _ChipRow(
          options: _cuisineOptions,
          isSelected: (option) => _selectedCuisine == option,
          onTap: (option) => setState(() => _selectedCuisine = option),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 18),
          MessageBanner(message: _errorMessage!),
        ],
        const SizedBox(height: 26),
        _ResultSection(
          isGenerating: _isGenerating,
          recipe: _recipe,
          isSaving: _isSaving,
          isSaved: _isSaved,
          shareWithCommunity: _shareWithCommunity,
          onSave: _saveRecipe,
          onShareChanged: (value) =>
              setState(() => _shareWithCommunity = value),
        ),
      ],
    );
  }

  Widget _bottomAction(BuildContext context) {
    final colors = context.colors;
    final ingredientCount =
        _splitIngredients(_ingredientsController.text).length;
    final hasIngredients = ingredientCount > 0;
    final label = _recipe == null ? 'Generate recipe' : 'Generate again';
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: colors.paper,
        border: Border(top: BorderSide(color: colors.divider)),
      ),
      child: AppButton(
        label: label,
        icon: Icons.arrow_forward_rounded,
        isLoading: _isGenerating,
        onPressed:
            _isGenerating || !hasIngredients ? null : _generateRecipe,
      ),
    );
  }

  String _firstName() {
    final trimmed = widget.user.name.trim();
    if (trimmed.isEmpty) return 'chef';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  List<String> _splitIngredients(String raw) {
    return raw
        .split(RegExp(r'[\n,]'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }
}

class _ScanCta extends StatelessWidget {
  const _ScanCta({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          decoration: BoxDecoration(
            color: colors.ink,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow('Try this', color: colors.accent),
                    const SizedBox(height: 8),
                    Text(
                      'Scan your fridge.',
                      style: AppType.serif(
                        colors.paper,
                        size: 24,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Snap one photo and ChefLens reads the shelves for you.',
                      style: AppType.body(
                        colors.paper.withValues(alpha: 0.7),
                        size: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.paper.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: colors.paper,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.options,
    required this.isSelected,
    required this.onTap,
  });

  final List<String> options;
  final bool Function(String option) isSelected;
  final void Function(String option) onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        primary: false,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          return _SelectChip(
            label: option,
            selected: isSelected(option),
            onTap: () => onTap(option),
          );
        },
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(
              color: selected ? colors.ink : colors.dividerStrong,
            ),
          ),
          child: Text(
            label,
            style: AppType.body(
              selected ? colors.paper : colors.ink,
              size: 13,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({
    required this.isGenerating,
    required this.recipe,
    required this.isSaving,
    required this.isSaved,
    required this.shareWithCommunity,
    required this.onSave,
    required this.onShareChanged,
  });

  final bool isGenerating;
  final GeneratedRecipe? recipe;
  final bool isSaving;
  final bool isSaved;
  final bool shareWithCommunity;
  final VoidCallback onSave;
  final ValueChanged<bool> onShareChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (isGenerating) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(colors.ink),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Cooking up your recipe.',
              style: AppType.serif(colors.ink, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              'Balancing flavor, timing, and steps.',
              style: AppType.body(colors.inkMuted, size: 14),
            ),
          ],
        ),
      );
    }
    if (recipe == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HairLine(strong: true),
          const SizedBox(height: 22),
          RecipeCard(
            recipe: recipe!,
            isSaved: isSaved,
            isSaving: isSaving,
            onSave: onSave,
            extraHeader: _ShareToggle(
              isPublic: shareWithCommunity,
              disabled: isSaving || isSaved,
              onChanged: onShareChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareToggle extends StatelessWidget {
  const _ShareToggle({
    required this.isPublic,
    required this.disabled,
    required this.onChanged,
  });

  final bool isPublic;
  final bool disabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Share with community'),
                const SizedBox(height: 4),
                Text(
                  isPublic
                      ? 'Anyone in the marketplace can find this.'
                      : 'Keep it private to your account.',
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
            onChanged: disabled ? null : onChanged,
          ),
        ],
      ),
    );
  }
}
