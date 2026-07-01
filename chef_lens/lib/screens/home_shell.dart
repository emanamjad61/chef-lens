import 'package:chef_lens/models/app_user.dart';
import 'package:chef_lens/screens/community_screen.dart';
import 'package:chef_lens/screens/my_recipes_screen.dart';
import 'package:chef_lens/screens/recipe_creation_screen.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final ApiClient api;
  final AppUser user;
  final Future<void> Function() onLogout;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _myRecipesKey = GlobalKey<MyRecipesScreenState>();
  final _communityKey = GlobalKey<CommunityScreenState>();

  void _switchTo(int tab) {
    setState(() => _index = tab);
    if (tab == 1) {
      _myRecipesKey.currentState?.refresh();
    } else if (tab == 2) {
      _communityKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pages = <Widget>[
      RecipeCreationScreen(
        api: widget.api,
        user: widget.user,
        onRecipeSaved: () {
          _myRecipesKey.currentState?.refresh();
          _communityKey.currentState?.refresh();
        },
      ),
      MyRecipesScreen(key: _myRecipesKey, api: widget.api),
      CommunityScreen(key: _communityKey, api: widget.api),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(
              isDarkMode: widget.isDarkMode,
              onToggleTheme: widget.onToggleTheme,
              onLogout: widget.onLogout,
            ),
            HairLine(),
            Expanded(
              child: IndexedStack(index: _index, children: pages),
            ),
            HairLine(),
            _BottomNav(
              index: _index,
              onSelect: _switchTo,
              accent: colors.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.paper,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          const BrandMark(compact: true),
          const Spacer(),
          ThemeToggleButton(
            isDarkMode: isDarkMode,
            onPressed: onToggleTheme,
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => onLogout(),
            icon: Icon(Icons.logout_rounded, color: colors.ink, size: 20),
            style: IconButton.styleFrom(
              minimumSize: const Size(40, 40),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.index,
    required this.onSelect,
    required this.accent,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = const [
      _NavItem('Create', Icons.auto_awesome_outlined),
      _NavItem('Saved', Icons.bookmark_outline_rounded),
      _NavItem('Community', Icons.public_outlined),
    ];
    return Container(
      color: colors.paper,
      padding: EdgeInsets.fromLTRB(
        4,
        6,
        4,
        MediaQuery.of(context).padding.bottom + 6,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _NavCell(
                item: items[i],
                selected: i == index,
                onTap: () => onSelect(i),
                accent: accent,
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.accent,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.ink : colors.inkFaint;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 2,
              color: selected ? accent : Colors.transparent,
            ),
            const SizedBox(height: 6),
            Icon(item.icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: AppType.eyebrow(color, size: 9, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
