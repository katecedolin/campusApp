import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';
import 'new_event_screen.dart'; // ← added

class EventPopupScreen extends StatelessWidget {
  const EventPopupScreen({
    super.key,
    this.title = 'Kat: Dr WC check in',
    required this.startsAt,
    required this.endsAt,
    this.recurrence = 'Repeats every 2 weeks',
    this.meetingProvider = 'Zoom Meeting',
    this.reminderMinutes = 10,
    this.guests = const [
      _Guest('Megan Carroll', 'mwelsh@sdsu.edu', isOrganizer: true),
      _Guest('Katarina Cedolin', 'kcedolin8770@sdsu.edu'),
    ],
    this.calendarName = 'My calendar',
    this.calendarEmail = 'kcedolin8770@sdsu.edu',
  });

  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String recurrence;
  final String meetingProvider;
  final int reminderMinutes;
  final List<_Guest> guests;
  final String calendarName;
  final String calendarEmail;

  String _formatRange(BuildContext context) {
    final l = MaterialLocalizations.of(context);
    final date = l.formatFullDate(startsAt);
    final startTime = l.formatTimeOfDay(TimeOfDay.fromDateTime(startsAt));
    final endTime = l.formatTimeOfDay(TimeOfDay.fromDateTime(endsAt));
    return '$date · $startTime–$endTime';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.calendar,
      title: 'Event',
      centerTitle: false,
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Material(
                    color: Colors.white,
                    elevation: 3,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header row with Edit button
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.event, color: Colors.black54),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.black87),
                                tooltip: 'Edit event',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const NewEventScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Date/time and recurrence
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Text(
                              _formatRange(context),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.black87),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            recurrence,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: Colors.black54),
                          ),

                          const SizedBox(height: 16),
                          const Divider(height: 1),

                          // Meeting link
                          _LineTile(
                            icon: Icons.videocam_rounded,
                            label: meetingProvider,
                            trailing: const Icon(Icons.expand_more,
                                color: Colors.black45),
                          ),

                          // Reminder
                          _LineTile(
                            icon: Icons.notifications_none_rounded,
                            label: '$reminderMinutes minutes before',
                          ),

                          // Guests
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                const Icon(Icons.group_outlined,
                                    color: Colors.black54),
                                const SizedBox(width: 12),
                                Text(
                                  '${guests.length} guest${guests.length == 1 ? '' : 's'}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700),
                                ),
                                const Spacer(),
                                Row(
                                  children: const [
                                    Icon(Icons.chat_bubble_outline_rounded,
                                        color: Colors.black54),
                                    SizedBox(width: 12),
                                    Icon(Icons.mail_outline_rounded,
                                        color: Colors.black54),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          for (final g in guests) _GuestTile(guest: g),

                          const SizedBox(height: 8),
                          const Divider(height: 1),

                          // Calendar section
                          _LineTile(
                            icon: Icons.calendar_today_outlined,
                            label: calendarName,
                            subtitle: calendarEmail,
                          ),

                          const SizedBox(height: 16),

                          // RSVP buttons
                          Row(
                            children: [
                              Expanded(
                                child: _RsvpButton(
                                  label: 'Yes',
                                  selected: true,
                                  onTap: () {},
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _RsvpButton(
                                  label: 'No',
                                  selected: false,
                                  onTap: () {},
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _RsvpButton(
                                  label: 'Maybe',
                                  selected: false,
                                  onTap: () {},
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------ small building blocks ------------ */

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.black54),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: textTheme.bodyLarge
                        ?.copyWith(color: Colors.black87, height: 1.2)),
                if (subtitle != null)
                  Text(subtitle!,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: Colors.black54, height: 1.25)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _Guest {
  const _Guest(this.name, this.email, {this.isOrganizer = false});
  final String name;
  final String email;
  final bool isOrganizer;
}

class _GuestTile extends StatelessWidget {
  const _GuestTile({required this.guest});
  final _Guest guest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.black12,
            child: Text(
              guest.name.isNotEmpty ? guest.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        guest.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (guest.isOrganizer) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Organizer',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  guest.email,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle, color: Colors.black45, size: 20),
        ],
      ),
    );
  }
}

class _RsvpButton extends StatelessWidget {
  const _RsvpButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.titleMedium;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? Colors.black87 : Colors.white,
        foregroundColor: selected ? Colors.white : Colors.black87,
        side: const BorderSide(color: Colors.black26),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: base?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
