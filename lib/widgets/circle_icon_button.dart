import 'package:flutter/material.dart';

class CircleMenuAction {
  const CircleMenuAction({
    required this.icon,
    required this.label,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onSelected;
}

/// Optional divider you can insert in the menu list.
class CircleMenuActionDivider extends CircleMenuAction {
  const CircleMenuActionDivider()
      : super(icon: Icons.remove, label: '__divider__', onSelected: _noop);
  static void _noop() {}
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.backgroundColor = const Color(0xFFE9E9E9),
    this.iconColor = Colors.black87,
    this.radius = 18,
    this.ripplePadding = 6,
    this.child,
    this.menuActions,          // optional menu
    this.menuOffsetY = 4,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color iconColor;
  final double radius;
  final double ripplePadding;
  final Widget? child;
  final List<CircleMenuAction>? menuActions;
  final double menuOffsetY;

  @override
  Widget build(BuildContext context) {
    final key = GlobalKey();

    Future<void> _openMenu() async {
      final actions = menuActions;
      if (actions == null || actions.isEmpty) {
        onTap(); // fallback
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
        color: Colors.white, // neutral white background
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        items: [
          for (int i = 0; i < actions.length; i++)
            if (actions[i] is CircleMenuActionDivider)
              const PopupMenuDivider() // light grey by default
            else
              PopupMenuItem<int>(
                value: i,
                // neutral text color
                textStyle: const TextStyle(color: Colors.black87),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(actions[i].icon, color: Colors.black87),
                  title: Text(
                    actions[i].label,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
              ),
        ],
      );

      if (selected != null && actions[selected] is! CircleMenuActionDivider) {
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
