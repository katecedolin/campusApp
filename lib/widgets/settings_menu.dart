import 'package:flutter/material.dart';
import '../screens/login_setup/settings_menu_screen.dart';
class SettingsMenuAction {
  const SettingsMenuAction({
    required this.icon,
    required this.label,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onSelected;
}

/// Optional divider (kept for parity with your user menu pattern).
class SettingsMenuActionDivider extends SettingsMenuAction {
  const SettingsMenuActionDivider()
      : super(icon: Icons.remove, label: '__divider__', onSelected: _noop);
  static void _noop() {}
}

/// Build the settings menu actions (single option as requested).
List<SettingsMenuAction> buildSettingsMenuActions(BuildContext context) {
  return [
    SettingsMenuAction(
      icon: Icons.tune_rounded,
      label: 'Setup settings',
      onSelected: () {
        // TODO: navigate to your settings flow or open a sheet
        // Example:
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsMenuScreen()));
      },
    ),
  ];
}
