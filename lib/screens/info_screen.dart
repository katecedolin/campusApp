import 'package:flutter/material.dart';
import 'package:test1/screens/info/recognition/recognition_screen.dart';
import '../shell/app_scaffold.dart';
import '../shell/navigation.dart';
import 'info/roster/roster_screen.dart';
import 'info/bylaws_screen.dart';
import 'info/contacts/contacts_screen.dart';
import 'info/forms/forms_screen.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.info,
      body: _InfoBody(),
    );
  }
}

class _InfoBody extends StatelessWidget {
  const _InfoBody();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final items = [
      _InfoItemData(title: 'Roster'),
      _InfoItemData(title: 'Bylaws'),
      _InfoItemData(title: 'Contacts'),
      _InfoItemData(title: 'Recognition', showWarning: true),
      _InfoItemData(title: 'Forms'),
    ];

    return Stack(
      children: [
        // Background image
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        // White overlay for readability
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.7)),
        ),

        // Foreground content
        Column(
          children: [
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final item in items)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: _InfoTile(item: item, colorScheme: scheme),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoItemData {
  const _InfoItemData({
    required this.title,
    this.showWarning = false,
  });

  final String title;
  final bool showWarning;
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.item, required this.colorScheme});
  final _InfoItemData item;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          // Open EVERYTHING with a direct MaterialPageRoute
          Widget page;
          switch (item.title) {
            case 'Roster':
              page = const RosterScreen();
              break;
            case 'Bylaws':
              page = const BylawsScreen();
              break;
            case 'Contacts':
              page = const ContactScreen();
              break;
            case 'Recognition':
              page = const RecognitionScreen();
              break;
            case 'Forms':
              page = const FormsScreen();
              break;
            default:
              page = _SimpleInfoPlaceholder(title: item.title);
          }

          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => page),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Row(
                children: [
                  if (item.showWarning)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.amber[800],
                      ),
                    ),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.black87),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Very small placeholder screen so every tile opens without named routes.
/// Replace each of these with your real screens when ready.
class _SimpleInfoPlaceholder extends StatelessWidget {
  const _SimpleInfoPlaceholder({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),
          SafeArea(
            child: Center(
              child: Text(
                '$title Page',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
