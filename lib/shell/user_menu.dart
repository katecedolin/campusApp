import 'package:flutter/material.dart';
import '../widgets/circle_icon_button.dart';
import '../screens/login_setup/switch_account_screen.dart';
import '../screens/login_setup/switch_org_screen.dart';
import '../screens/login_setup/sdsu_sign_in_screen.dart';
List<CircleMenuAction> buildUserMenuActions(BuildContext context) {
  return [
    CircleMenuAction(
      icon: Icons.swap_horiz,
      label: 'Switch organization',
      onSelected: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SwitchOrgScreen()),
        );
      },

    ),
    CircleMenuAction(
      icon: Icons.switch_account,
      label: 'Switch account',
      onSelected: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SwitchAccountScreen()),
        );
      },

    ),
    const CircleMenuActionDivider(),
    CircleMenuAction(
      icon: Icons.logout,
      label: 'Sign out',
      onSelected: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SDSUSignInScreen()));
      },
    ),
  ];
}
