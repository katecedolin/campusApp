import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';

class MeetingSchedulerScreen extends StatefulWidget {
  const MeetingSchedulerScreen({super.key});

  @override
  State<MeetingSchedulerScreen> createState() => _MeetingSchedulerScreenState();
}

class _MeetingSchedulerScreenState extends State<MeetingSchedulerScreen> {
  DateTime _visibleMonth = _firstDayOfMonth(DateTime.now());
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime = const TimeOfDay(hour: 16, minute: 0);

  final TextEditingController _participantCtrl = TextEditingController();
  final List<String> _participants = [];

  static DateTime _firstDayOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
    });
  }

  void _prevMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        // Light, black/white themed
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black87,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _addParticipant() {
    final text = _participantCtrl.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _participants.add(text);
        _participantCtrl.clear();
      });
    }
  }

  @override
  void dispose() {
    _participantCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.calendar,
      title: 'Schedule Meeting',
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Material(
                    color: Colors.white,
                    elevation: 3,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Title
                          Text(
                            'Select a Date & Time',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Month header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left_rounded),
                                onPressed: _prevMonth,
                              ),
                              Text(
                                '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right_rounded),
                                onPressed: _nextMonth,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Calendar grid
                          _MonthGrid(
                            month: _visibleMonth,
                            selected: _selectedDate,
                            onSelect: (d) => setState(() => _selectedDate = d),
                          ),
                          const SizedBox(height: 16),

                          // Time picker row
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded,
                                  color: Colors.black87),
                              const SizedBox(width: 8),
                              Text(
                                _selectedTime != null
                                    ? 'Time: ${_selectedTime!.format(context)}'
                                    : 'Pick a time',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(color: Colors.black87),
                              ),
                              const Spacer(),
                              OutlinedButton(
                                onPressed: _pickTime,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black87,
                                  side: const BorderSide(color: Colors.black38),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Choose Time'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Add participants (replaces “Time zone”)
                          Text(
                            'Add participants',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _participantCtrl,
                                  onSubmitted: (_) => _addParticipant(),
                                  decoration: InputDecoration(
                                    hintText: 'Enter email or name',
                                    filled: true,
                                    fillColor:
                                    Colors.black.withOpacity(0.04),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: Colors.black26),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: Colors.black26),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: Colors.black87, width: 1.2),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: _addParticipant,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black87,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Chips
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (int i = 0; i < _participants.length; i++)
                                Chip(
                                  label: Text(_participants[i]),
                                  backgroundColor:
                                  Colors.black.withOpacity(0.06),
                                  deleteIconColor: Colors.black54,
                                  onDeleted: () => setState(
                                          () => _participants.removeAt(i)),
                                ),
                            ],
                          ),

                          const Spacer(),

                          // Schedule button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // TODO: hook up your scheduling logic
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Meeting scheduled (mock)'),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black87,
                                foregroundColor: Colors.white,
                                padding:
                                const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.event_available_rounded),
                              label: const Text(
                                'Schedule',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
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

/* -------------------- Month Grid -------------------- */

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final firstWeekday = first.weekday; // 1=Mon..7=Sun
    final leading = (firstWeekday + 6) % 7; // Mon-based leading blanks
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final totalCells = leading + daysInMonth;
    final rows = (totalCells / 7).ceil();

    // Weekday header
    final header = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        _Wd('SUN'),
        _Wd('MON'),
        _Wd('TUE'),
        _Wd('WED'),
        _Wd('THU'),
        _Wd('FRI'),
        _Wd('SAT'),
      ],
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: header,
        ),
        const Divider(height: 8),
        Column(
          children: List.generate(rows, (r) {
            return Row(
              children: List.generate(7, (c) {
                final idx = r * 7 + c;
                final day = idx - leading + 1;
                final inMonth = day >= 1 && day <= daysInMonth;

                DateTime? thisDate;
                if (inMonth) {
                  thisDate = DateTime(month.year, month.month, day);
                }

                final bool isSelected = thisDate != null &&
                    selected != null &&
                    selected!.year == thisDate.year &&
                    selected!.month == thisDate.month &&
                    selected!.day == thisDate.day;

                return Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Material(
                        color: isSelected ? Colors.black87 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: thisDate == null
                              ? null
                              : () => onSelect(thisDate!),
                          child: Center(
                            child: Text(
                              inMonth ? '$day' : '',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                              ),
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

class _Wd extends StatelessWidget {
  const _Wd(this.t);
  final String t;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          t,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }
}

/* -------------------- Helpers -------------------- */

const _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
