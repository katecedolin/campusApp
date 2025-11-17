import 'package:flutter/material.dart';
import 'theme.dart';
import 'shell/navigation.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/finances_screen.dart';
import 'screens/info_screen.dart';

void main() => runApp(const CampusApp());

class CampusApp extends StatelessWidget {
  const CampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      // 👇👇 Add this route generator
      onGenerateRoute: (settings) {
        late Widget page;

        switch (settings.name) {
          case '/messages':
            page = const MessagesScreen();
            break;
          case '/calendar':
            page = const CalendarScreen();
            break;
          case '/finances':
            page = const FinancesScreen();
            break;
          case '/info':
            page = const InfoScreen();
            break;
          case '/home':
          default:
            page = const HomeScreen();
        }

        // 👇 This disables transitions completely
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => page,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        );
      },
      initialRoute: '/home',
    );


  }
}
