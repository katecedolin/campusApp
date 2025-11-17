import 'package:flutter/material.dart';
import '../shell/app_scaffold.dart';
import '../shell/navigation.dart';
import 'calendar/carpool/new_carpool_screen.dart';
import 'calendar/carpool/existing_carpool_screen.dart';
import 'calendar/event_popup_screen.dart';
import 'calendar/new_event_screen.dart';
import 'calendar/meeting_scheduler_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.calendar,
      body: _CalendarBody(),
    );
  }
}

class _CalendarBody extends StatelessWidget {
  const _CalendarBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final monthName = _monthNames[now.month - 1];

    // extra space so the last card doesn’t hide behind the FAB + bottom nav
    final double bottomPad = kBottomNavigationBarHeight + 80;

    return Stack(
      children: [
        // ---- SAME BACKGROUND AS INFO PAGE ----
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.75)),
        ),

        // -------- Scrollable content --------
        ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            // Next Event (now a button)
            _NextEventCard(
              onTap: () {
                // Example times; pass your real event data when wired up
                final start = DateTime(now.year, now.month, now.day, 11, 00);
                final end = start.add(const Duration(minutes: 30));
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EventPopupScreen(
                      title: 'MLC Class Visit',
                      startsAt: start,
                      endsAt: end,
                      recurrence: 'One-time event',
                      meetingProvider: 'Zoom Meeting',
                    ),
                  ),
                );
              },
              title: 'MLC Class Visit • Mon 11:00 AM',
            ),

            const SizedBox(height: 16),

            // Month header
            Text(
              monthName,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),

            // Calendar box (black & white)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: _MonthCalendar(date: now),
            ),

            const SizedBox(height: 20),

            // Carpools card (black & white)
            Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Carpools',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _CarpoolTile(
                      icon: Icons.directions_car_filled_rounded,
                      title: 'To Campus • 8:30 AM',
                      subtitle: 'Leaves from Downtown',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ExistingCarpoolScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    _CarpoolTile(
                      icon: Icons.directions_car_filled_rounded,
                      title: 'From Campus • 5:10 PM',
                      subtitle: 'Drops at City Center',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ExistingCarpoolScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: bottomPad),
          ],
        ),

        // -------- Fixed FAB with upward dropdown menu (black) --------
        Positioned(
          right: 16,
          bottom: kBottomNavigationBarHeight - 35,
          child: _FabMenu(
            mainColor: Colors.black87,
            onAddEvent: () {
              // TODO: open add-event flow
            },
            onNewCarpool: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const NewCarpoolScreen()),
              );
            },
            onScheduleMeeting: () {
              // TODO: open add-event flow
            },
          ),
        ),
      ],
    );
  }
}

/// Tappable "Next Event" card
class _NextEventCard extends StatelessWidget {
  const _NextEventCard({
    required this.onTap,
    required this.title,
  });

  final VoidCallback onTap;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(16);

    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.black12,
                child: Icon(Icons.event, color: Colors.black87),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next Event:', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(title, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating “speed-dial” style FAB that expands actions upward.
class _FabMenu extends StatefulWidget {
  const _FabMenu({
    required this.mainColor,
    required this.onAddEvent,
    required this.onNewCarpool,
    required this.onScheduleMeeting,
  });

  final Color mainColor;
  final VoidCallback onAddEvent;
  final VoidCallback onNewCarpool;
  final VoidCallback onScheduleMeeting;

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
    if (_open) {
      _c.forward();
    } else {
      _c.reverse();
    }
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
              child: const SizedBox.shrink(),
            ),
          ),
        IgnorePointer(
          ignoring: !_open,
          child: FadeTransition(
            opacity: _opacity,
            child: Padding(
              padding: EdgeInsets.only(bottom: 64 + _slide.value),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _MiniAction(
                    icon: Icons.event_available,
                    label: 'Add event',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NewEventScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _MiniAction(
                    icon: Icons.directions_car_rounded,
                    label: 'New carpool',
                    onTap: () {
                      _toggle();
                      widget.onNewCarpool();
                    },
                  ),
                  const SizedBox(height: 10),
                  _MiniAction(
                    icon: Icons.groups,
                    label: 'Schedule a meeting',
                    //MeetingSchedulerScreen
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MeetingSchedulerScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        FloatingActionButton(
          heroTag: 'calendarFab',
          backgroundColor: widget.mainColor,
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

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: Colors.black87),
              const SizedBox(width: 10),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple calendar grid for the given month (Mon–Sun), highlights 'today'
class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final firstOfMonth = DateTime(date.year, date.month, 1);
    final firstWeekday = firstOfMonth.weekday; // 1=Mon ... 7=Sun
    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;

    final leading = (firstWeekday + 6) % 7; // Mon=0..Sun=6
    final totalCells = leading + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final today = DateTime.now();

    return Column(
      children: [
        // Weekday headers
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _WeekHd('Mon'),
              _WeekHd('Tue'),
              _WeekHd('Wed'),
              _WeekHd('Thu'),
              _WeekHd('Fri'),
              _WeekHd('Sat'),
              _WeekHd('Sun'),
            ],
          ),
        ),
        const Divider(height: 8),
        // Grid
        Column(
          children: List.generate(rows, (r) {
            return Row(
              children: List.generate(7, (c) {
                final idx = r * 7 + c;
                final dayNum = idx - leading + 1;
                final inMonth = dayNum >= 1 && dayNum <= daysInMonth;

                final isToday = inMonth &&
                    today.year == date.year &&
                    today.month == date.month &&
                    today.day == dayNum;

                return Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isToday ? Colors.black87 : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            inMonth ? '$dayNum' : '',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                              color: isToday ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }
}

class _WeekHd extends StatelessWidget {
  const _WeekHd(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }
}

class _CarpoolTile extends StatelessWidget {
  const _CarpoolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.04),
            borderRadius: radius,
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.black12,
                child: Icon(icon, color: Colors.black87),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.black87)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.black87)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}

const _monthNames = <String>[
  'January','February','March','April','May','June',
  'July','August','September','October','November','December'
];
