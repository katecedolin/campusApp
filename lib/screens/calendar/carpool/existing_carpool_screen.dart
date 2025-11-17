import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';
import 'finished_carpool_screen.dart';

class ExistingCarpoolScreen extends StatelessWidget {
  const ExistingCarpoolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.calendar,
      body: _ExistingCarpoolBody(),
    );
  }
}

class _ExistingCarpoolBody extends StatelessWidget {
  const _ExistingCarpoolBody();

  @override
  Widget build(BuildContext context) {
    // Mock content — wire these up to real data later
    const String name = 'Morning to Campus';
    const int signups = 10;
    final String dateStr =
        '${DateTime.now().month}/${DateTime.now().day}/${DateTime.now().year}  •  8:30 AM';
    const String description =
        'Leaves from Downtown Garage, picks up at Oak & 5th. '
        'Return ride available at 5:10 PM from the student lot.';

    return Stack(
      children: [
        // Background image + white veil
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.75)),
        ),

        // Content
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Card(
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        'Existing: $name',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),

                      _InfoRow(label: 'Sign ups', value: '$signups'),
                      const SizedBox(height: 6),
                      _InfoRow(label: 'Event date', value: dateStr),

                      const SizedBox(height: 14),
                      const Divider(height: 1),

                      const SizedBox(height: 14),
                      Text(
                        'Event description',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.black87),
                      ),

                      const SizedBox(height: 22),

                      // Build Carpool button (black/white)
                      Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 220,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black87,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const FinishedCarpoolScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              'Build Carpool',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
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
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: Colors.black54, fontWeight: FontWeight.w600);
    final valueStyle =
    Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700);

    return Row(
      children: [
        Text(label, style: labelStyle),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: valueStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
