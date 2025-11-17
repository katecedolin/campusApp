import 'package:flutter/material.dart';
import '../widgets/circle_icon_button.dart';
import 'navigation.dart';
import 'user_menu.dart'; // keep if you still need user actions elsewhere
import '../widgets/settings_icon_button.dart';
import '../widgets/settings_menu.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.currentTab,
    required this.body,
    this.drawer,
    this.title,
    this.centerTitle = true,
    this.userMenuActions, // optional override (still supported)
  });

  final NavTab currentTab;
  final Widget body;
  final Widget? drawer;
  final String? title;
  final bool centerTitle;
  final List<CircleMenuAction>? userMenuActions;

  @override
  Widget build(BuildContext context) {
    // Build the user dropdown actions.
    final defaultActions = buildUserMenuActions(context);
    final mergedActions = <CircleMenuAction>[
      // Keep "open drawer" available via the dropdown so you don't lose that behavior.

      const CircleMenuActionDivider(),
      ...(userMenuActions ?? defaultActions),
    ];

    return Scaffold(
      drawer: drawer,
      body: SafeArea(
        child: _AdaptiveWidth(
          child: Column(
            children: [
              // Top row (original spacing & layout preserved)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    // LEFT: account circle — now with dropdown menu
                    CircleIconButton(
                      icon: Icons.account_circle_rounded,
                      onTap: () => Scaffold.of(context).openDrawer(), // fallback if menu not provided
                      menuActions: mergedActions, // <-- makes the dropdown appear
                    ),
                    const SizedBox(width: 8),

                    // TITLE (centered by default)
                    Expanded(
                      child: Text(
                        title ?? currentTab.title,
                        textAlign:
                        centerTitle ? TextAlign.center : TextAlign.start,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ),

                    // RIGHT: settings — dropdown remains
                    SettingsIconButton(
                      menuActions: buildSettingsMenuActions(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // original height

              // Page content
              Expanded(child: body),
            ],
          ),
        ),
      ),

      // Bottom nav (shared)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: NavTab.values.indexOf(currentTab),
        onTap: (i) {
          final next = NavTab.values[i];
          if (next != currentTab) {
            Navigator.of(context).pushReplacementNamed(next.route);
          }
        },
        items: [
          for (final t in NavTab.values)
            BottomNavigationBarItem(icon: Icon(t.icon), label: t.title),
        ],
      ),
    );
  }
}

class _AdaptiveWidth extends StatelessWidget {
  const _AdaptiveWidth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final width = c.maxWidth;
      final max = width > 700 ? 700.0 : width;
      final sidePad = width > 700 ? (width - max) / 2 : 16.0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: sidePad),
        child: child,
      );
    });
  }
}
