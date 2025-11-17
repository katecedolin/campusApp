import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';

class NewEventScreen extends StatefulWidget {
  const NewEventScreen({super.key});

  @override
  State<NewEventScreen> createState() => _NewEventScreenState();
}

class _NewEventScreenState extends State<NewEventScreen> {
  final _titleCtrl = TextEditingController();
  bool _allDay = false;
  bool _createShifts = false; // <-- new toggle

  DateTime _start = DateTime.now().add(const Duration(hours: 1));
  DateTime _end = DateTime.now().add(const Duration(hours: 2));

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (_allDay) {
      setState(() {
        _start = DateTime(date.year, date.month, date.day);
        _end = DateTime(date.year, date.month, date.day);
      });
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null) return;
    setState(() {
      _start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (!_end.isAfter(_start)) {
        _end = _start.add(const Duration(hours: 1));
      }
    });
  }

  Future<void> _pickEnd() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (_allDay) {
      setState(() {
        _end = DateTime(date.year, date.month, date.day);
      });
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_end),
    );
    if (time == null) return;
    setState(() {
      _end = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (!_end.isAfter(_start)) {
        _end = _start.add(const Duration(hours: 1));
      }
    });
  }

  String _fmtDateTime(DateTime dt) {
    final l = MaterialLocalizations.of(context);
    return '${l.formatMediumDate(dt)}  ${_allDay ? '' : l.formatTimeOfDay(TimeOfDay.fromDateTime(dt))}';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.calendar,
      centerTitle: false,
      title: 'New Event',
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Header actions row
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        // TODO: persist event
                        Navigator.of(context).maybePop();
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Main card
                Material(
                  color: Colors.white,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Title
                        TextField(
                          controller: _titleCtrl,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Add title',
                            border: InputBorder.none,
                          ),
                        ),

                        // "Event" chip
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: const Text(
                              'Event',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),
                        const Divider(height: 1),

                        // All-day switch
                        _RowTile(
                          leading: const Icon(Icons.access_time,
                              color: Colors.black54),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text('All-day',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87)),
                              ),
                              Switch(
                                value: _allDay,
                                onChanged: (v) => setState(() => _allDay = v),
                              ),
                            ],
                          ),
                        ),

                        // Start / End pickers
                        _RowTile(
                          leading: const SizedBox(width: 24),
                          child: _PickerRow(
                            label: _fmtDateTime(_start),
                            onTap: _pickStart,
                          ),
                        ),
                        _RowTile(
                          leading: const SizedBox(width: 24),
                          child: _PickerRow(
                            label: _fmtDateTime(_end),
                            onTap: _pickEnd,
                          ),
                        ),

                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.black87),
                          child: const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('More options'),
                          ),
                        ),

                        const Divider(height: 1),

                        // Add guests
                        _RowTile(
                          leading: const Icon(Icons.person_outline,
                              color: Colors.black54),
                          child: const _SimpleRowLabel(text: 'Add guests'),
                          onTap: () {
                            // TODO: open guest picker
                          },
                        ),

                        // Add video conferencing
                        _RowTile(
                          leading: const Icon(Icons.videocam_outlined,
                              color: Colors.black54),
                          child: const _SimpleRowLabel(
                              text: 'Add video conferencing'),
                          onTap: () {
                            // TODO
                          },
                        ),

                        // Add room
                        _RowTile(
                          leading: const Icon(Icons.meeting_room_outlined,
                              color: Colors.black54),
                          child:
                          const _SimpleRowLabel(text: 'Add room'),
                          onTap: () {},
                        ),

                        // Add location
                        _RowTile(
                          leading: const Icon(Icons.location_on_outlined,
                              color: Colors.black54),
                          child: const _SimpleRowLabel(text: 'Add location'),
                          onTap: () {},
                        ),

                        const Divider(height: 1),

                        // NEW: Create Shifts toggle
                        _RowTile(
                          leading: const Icon(Icons.schedule_rounded,
                              color: Colors.black54),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Create shifts',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87),
                                ),
                              ),
                              Switch(
                                value: _createShifts,
                                onChanged: (v) =>
                                    setState(() => _createShifts = v),
                              ),
                            ],
                          ),
                        ),
                        if (_createShifts)
                          const Padding(
                            padding: EdgeInsets.only(left: 40, bottom: 8),
                            child: Text(
                              'You can define shift times after saving this event.',
                              style: TextStyle(
                                  color: Colors.black54, fontSize: 14),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------- Supporting widgets ---------- */

class _RowTile extends StatelessWidget {
  const _RowTile({
    required this.leading,
    required this.child,
    this.onTap,
  });

  final Widget leading;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(width: 28, child: Center(child: leading)),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );

    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: row,
      );
    }
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: row,
      ),
    );
  }
}

class _SimpleRowLabel extends StatelessWidget {
  const _SimpleRowLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.onTap,
    this.trailingText,
  });

  final String label;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailingText != null)
            Text(trailingText!, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
