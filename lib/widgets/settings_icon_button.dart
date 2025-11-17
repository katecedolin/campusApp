import 'package:flutter/material.dart';
import 'settings_menu.dart';

class SettingsIconButton extends StatelessWidget {
  const SettingsIconButton({
    super.key,
    this.onTap,                          // fallback if no menuActions provided
    this.backgroundColor = const Color(0xFFE9E9E9),
    this.iconColor = Colors.black87,
    this.radius = 18,
    this.ripplePadding = 6,
    this.menuActions,
    this.menuOffsetY = 4,
    this.icon = Icons.settings_rounded,
    this.child,
  });

  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color iconColor;
  final double radius;
  final double ripplePadding;
  final List<SettingsMenuAction>? menuActions;
  final double menuOffsetY;
  final IconData icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final key = GlobalKey();

    Future<void> _openMenu() async {
      final actions = menuActions;
      if (actions == null || actions.isEmpty) {
        // fallback to onTap if no menu items supplied
        onTap?.call();
        return;
      }

      final renderBox = key.currentContext!.findRenderObject() as RenderBox;
      final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

      final topLeft = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;

      final position = RelativeRect.fromLTRB(
        topLeft.dx,
        topLeft.dy + size.height + menuOffsetY,
        overlay.size.width - topLeft.dx - size.width,
        0,
      );

      final selected = await showMenu<int>(
        context: context,
        position: position,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        // Black/white/grey theming for the popup items
        items: [
          for (int i = 0; i < actions.length; i++)
            if (actions[i] is SettingsMenuActionDivider)
              const PopupMenuDivider()
            else
              PopupMenuItem<int>(
                value: i,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(actions[i].icon, color: Colors.black87),
                  title: Text(
                    actions[i].label,
                    style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
        ],
      );

      if (selected != null && actions[selected] is! SettingsMenuActionDivider) {
        actions[selected].onSelected();
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkResponse(
        key: key,
        onTap: _openMenu,
        radius: radius + ripplePadding,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: backgroundColor,
          child: child ?? Icon(icon, color: iconColor),
        ),
      ),
    );
  }
}
