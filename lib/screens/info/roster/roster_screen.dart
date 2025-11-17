import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';
import 'add_roster_screen.dart';

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  final TextEditingController _search = TextEditingController();

  // Mock data – replace with your data source
  final List<_Person> _people = <_Person>[
    _Person(title: 'President', name: 'Avery Chen', redId: 'R1234567', isExec: true),
    _Person(title: 'Vice President', name: 'Miguel Ortiz', redId: 'R2233445', isExec: true),
    _Person(title: 'Treasurer', name: 'Priya Patel', redId: 'R9988776', isExec: true),
    _Person(title: 'Member', name: 'Liam Johnson', redId: 'R4455667'),
    _Person(title: 'Member', name: 'Sofia Garcia', redId: 'R1122334'),
    _Person(title: 'Member', name: 'Noah Kim', redId: 'R7788990'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final query = _search.text.trim().toLowerCase();
    final results = _people.where((p) {
      if (query.isEmpty) return true;
      return p.name.toLowerCase().contains(query) ||
          p.redId.toLowerCase().contains(query) ||
          p.title.toLowerCase().contains(query);
    }).toList();

    return AppScaffold(
      currentTab: NavTab.info, // still on Info tab in the shared shell
      body: Stack(
        children: [
          // Background (same as other pages)
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Foreground content
          Column(
            children: [
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search roster',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: const Color(0xFFF3F3F3),
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.black12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.black12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.black87, width: 1.5),
                    ),
                  ),
                ),
              ),

              // List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = results[i];
                    return Material(
                      color: Colors.white,
                      elevation: 2,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          // TODO: open person detail
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12,
                          ),
                          child: Row(
                            children: [
                              // Title block on the left (small)
                              Container(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.04),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  p.title,
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Name + ID
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      p.redId,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),

                              // Exec star (if applicable)
                              if (p.isExec) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.star, color: Colors.black87),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 84), // keep clear of bottom nav
            ],
          ),

          // Drop-up FAB with only “Add person”
          Positioned(
            right: 16,
            bottom: kBottomNavigationBarHeight - 35,
            child: _FabMenu(
              onAddPerson: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddRosterScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Person {
  const _Person({
    required this.title,
    required this.name,
    required this.redId,
    this.isExec = false,
  });

  final String title;
  final String name;
  final String redId;
  final bool isExec;
}

/* ---------- Minimal one-action FAB menu (upward) ---------- */

class _FabMenu extends StatefulWidget {
  const _FabMenu({required this.onAddPerson});
  final VoidCallback onAddPerson;

  @override
  State<_FabMenu> createState() => _FabMenuState();
}

class _FabMenuState extends State<_FabMenu> with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  late final Animation<double> _opacity =
  CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<double> _slide =
  Tween<double>(begin: 12, end: 0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

  void _toggle() {
    setState(() => _open = !_open);
    if (_open) _c.forward(); else _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        if (_open)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _toggle,
            ),
          ),
        IgnorePointer(
          ignoring: !_open,
          child: FadeTransition(
            opacity: _opacity,
            child: Padding(
              padding: EdgeInsets.only(bottom: 64 + _slide.value),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    _toggle();
                    widget.onAddPerson();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded, size: 20, color: Colors.black87),
                        SizedBox(width: 10),
                        Text('Add person'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        FloatingActionButton(
          heroTag: 'rosterFab',
          backgroundColor: Colors.black87,
          foregroundColor: Colors.white,
          onPressed: _toggle,
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0.0,
            duration: const Duration(milliseconds: 160),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
