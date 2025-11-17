import 'package:flutter/material.dart';
import '../shell/app_scaffold.dart';
import '../shell/navigation.dart';

import '../widgets/notification_card.dart';
import '../models/notification_item.dart';
import 'notification_popup_screen.dart'; // <— import popup

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentTab: NavTab.home,
      drawer: const _MainDrawer(),
      body: const _HomeTabBody(),
    );
  }
}

/// ---- Home tab content (fixed hero background + scrolling notifications) ----
class _HomeTabBody extends StatelessWidget {
  const _HomeTabBody();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final double heroHeight = width * 9 / 16;

    return Stack(
      children: [
        // ---------- FIXED BACKGROUND (doesn't move) ----------
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: heroHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/hero.png',
                  fit: BoxFit.cover,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.25)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ---------- SCROLLING FOREGROUND ----------
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: heroHeight - 50)),

            // ---- White notifications section ----
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Notifications',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    // Notification list
                    Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: Theme.of(context).colorScheme.copyWith(
                          primary: Colors.black87,
                          onPrimary: Colors.white,
                          primaryContainer: const Color(0xFFF5F5F5),
                          onPrimaryContainer: Colors.black87,
                          surface: Colors.white,
                          onSurface: Colors.black87,
                          surfaceVariant: const Color(0xFFEAEAEA),
                          outline: Colors.black26,
                        ),
                        cardColor: const Color(0xFFF5F5F5),
                        dividerColor: Colors.black12,
                        iconTheme: const IconThemeData(color: Colors.black87),
                        textTheme: Theme.of(context)
                            .textTheme
                            .apply(bodyColor: Colors.black87, displayColor: Colors.black87),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 12,
                        itemBuilder: (context, i) {
                          final item = mockNotifications[i % mockNotifications.length];

                          // 🔽 Make each card clickable
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  opaque: false, // lets background show through
                                  barrierColor: Colors.black38,
                                  pageBuilder: (_, __, ___) =>
                                      NotificationPopupScreen(item: item),
                                ),
                              );
                            },
                            child: NotificationCard(item: item),
                          );
                        },
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                      ),
                    ),

                    const SizedBox(height: 24),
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

/// ---- Drawer (unchanged) ----
class _MainDrawer extends StatelessWidget {
  const _MainDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: const [
            ListTile(
              leading: CircleAvatar(radius: 20, child: Icon(Icons.school)),
              title: Text('Your Profile'),
              subtitle: Text('student.name@university.edu'),
            ),
            Divider(),
            ListTile(leading: Icon(Icons.home_rounded), title: Text('Home')),
            ListTile(leading: Icon(Icons.settings_rounded), title: Text('Settings')),
            ListTile(leading: Icon(Icons.help_outline_rounded), title: Text('Help & Feedback')),
          ],
        ),
      ),
    );
  }
}
