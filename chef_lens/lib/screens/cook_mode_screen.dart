import 'package:chef_lens/models/generated_recipe.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CookModeScreen extends StatefulWidget {
  const CookModeScreen({super.key, required this.recipe});

  final GeneratedRecipe recipe;

  @override
  State<CookModeScreen> createState() => _CookModeScreenState();
}

class _CookModeScreenState extends State<CookModeScreen> {
  late final PageController _controller;
  late final List<bool> _completed;
  int _index = 0;

  // Cook mode forces its own dark "kitchen" palette regardless of the app
  // theme — high contrast, big type, no chrome.
  static const _bg = Color(0xFF111110);
  static const _surface = Color(0xFF1A1A18);
  static const _ink = Color(0xFFF5EFDF);
  static const _muted = Color(0xFF8A8478);
  static const _accent = Color(0xFFE8835A);

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _completed = List<bool>.filled(widget.recipe.steps.length, false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
  }

  void _toggleCurrent() {
    setState(() => _completed[_index] = !_completed[_index]);
  }

  void _goNext() {
    if (_index >= widget.recipe.steps.length - 1) return;
    _controller.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    if (_index <= 0) return;
    _controller.previousPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    if (steps.isEmpty) {
      return Scaffold(
        backgroundColor: _bg,
        body: const Center(
          child: Text('No steps in this recipe.'),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _bg,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                index: _index,
                total: steps.length,
                completed: _completed.where((c) => c).length,
                onClose: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: steps.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    return _StepPanel(
                      number: index + 1,
                      title: widget.recipe.title,
                      text: steps[index],
                      completed: _completed[index],
                      onToggle: index == _index ? _toggleCurrent : null,
                    );
                  },
                ),
              ),
              _BottomBar(
                index: _index,
                total: steps.length,
                onBack: _goBack,
                onNext: _goNext,
                onFinish: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.index,
    required this.total,
    required this.completed,
    required this.onClose,
  });

  final int index;
  final int total;
  final int completed;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COOK MODE',
                  style:
                      AppType.eyebrow(_CookModeScreenState._accent),
                ),
                const SizedBox(height: 6),
                Text(
                  '$completed of $total steps done',
                  style: AppType.body(
                    _CookModeScreenState._muted,
                    size: 12,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(
              Icons.close_rounded,
              color: _CookModeScreenState._ink,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPanel extends StatelessWidget {
  const _StepPanel({
    required this.number,
    required this.title,
    required this.text,
    required this.completed,
    required this.onToggle,
  });

  final int number;
  final String title;
  final String text;
  final bool completed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STEP',
            style: AppType.eyebrow(_CookModeScreenState._muted),
          ),
          const SizedBox(height: 6),
          Text(
            number.toString().padLeft(2, '0'),
            style: AppType.display(
              _CookModeScreenState._ink,
              size: 132,
              height: 0.9,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: AppType.serif(
                      _CookModeScreenState._ink,
                      size: 22,
                      weight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    title.toUpperCase(),
                    style: AppType.eyebrow(_CookModeScreenState._muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                color: completed
                    ? _CookModeScreenState._accent.withValues(alpha: 0.16)
                    : _CookModeScreenState._surface,
              ),
              child: Row(
                children: [
                  Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: completed
                        ? _CookModeScreenState._accent
                        : _CookModeScreenState._muted,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      completed
                          ? 'Step complete'
                          : 'Mark this step complete',
                      style: AppType.body(
                        completed
                            ? _CookModeScreenState._accent
                            : _CookModeScreenState._ink,
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.total,
    required this.onBack,
    required this.onNext,
    required this.onFinish,
  });

  final int index;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final last = index >= total - 1;
    final canGoBack = index > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(total, (i) {
              final isActive = i == index;
              final isDone = i < index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 22 : 6,
                height: 4,
                decoration: BoxDecoration(
                  color: isActive
                      ? _CookModeScreenState._accent
                      : isDone
                          ? _CookModeScreenState._ink.withValues(alpha: 0.45)
                          : _CookModeScreenState._ink.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 52,
                child: OutlinedButton(
                  onPressed: canGoBack ? onBack : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _CookModeScreenState._ink,
                    backgroundColor: _CookModeScreenState._surface,
                    disabledForegroundColor: _CookModeScreenState._muted,
                    side: BorderSide(
                      color:
                          _CookModeScreenState._ink.withValues(alpha: 0.18),
                    ),
                    minimumSize: Size.zero,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  child: const Icon(Icons.arrow_back_rounded, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: last ? onFinish : onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _CookModeScreenState._accent,
                      foregroundColor: _CookModeScreenState._bg,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                      textStyle: AppType.button(_CookModeScreenState._bg),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(last ? 'FINISH' : 'NEXT STEP'),
                        const SizedBox(width: 8),
                        Icon(
                          last
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

