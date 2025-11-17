import 'package:flutter/material.dart';

enum NavTab { home, messages, calendar, finances, info }

extension NavTabMeta on NavTab {
  String get title => switch (this) {
    NavTab.home => 'Home',
    NavTab.messages => 'Messages',
    NavTab.calendar => 'Calendar',
    NavTab.finances => 'Finances',
    NavTab.info => 'Info',
  };

  IconData get icon => switch (this) {
    NavTab.home => Icons.home_rounded,
    NavTab.messages => Icons.send_rounded,
    NavTab.calendar => Icons.calendar_month,
    NavTab.finances => Icons.attach_money,
    NavTab.info => Icons.info_rounded,
  };

  String get route => switch (this) {
    NavTab.home => '/home',
    NavTab.messages => '/messages',
    NavTab.calendar => '/calendar',
    NavTab.finances => '/finances',
    NavTab.info => '/info',
  };

  static NavTab fromRoute(String? route) => switch (route) {
    '/messages' => NavTab.messages,
    '/calendar' => NavTab.calendar,
    '/finances' => NavTab.finances,
    '/info' => NavTab.info,
    _ => NavTab.home,
  };
}
