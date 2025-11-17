import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';

class FinishedCarpoolScreen extends StatefulWidget {
  const FinishedCarpoolScreen({super.key});

  @override
  State<FinishedCarpoolScreen> createState() => _FinishedCarpoolScreenState();
}

class _FinishedCarpoolScreenState extends State<FinishedCarpoolScreen> {
  bool _sendWaiver = false;

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.calendar,
      body: _FinishedCarpoolBody(),
    );
  }
}

class _FinishedCarpoolBody extends StatefulWidget {
  const _FinishedCarpoolBody({super.key});

  @override
  State<_FinishedCarpoolBody> createState() => _FinishedCarpoolBodyState();
}

class _FinishedCarpoolBodyState extends State<_FinishedCarpoolBody> {
  bool _sendWaiver = false;

  @override
  Widget build(BuildContext context) {
    // Mock data; replace with real model later
    const String carpoolName = 'Morning to Campus';
    const String carName = 'Car 1';
    const String driver = 'Jordan Miles';
    const passengers = <String>['Ava C.', 'Kenji P.'];
    const selfDrivers = <String>['Priya R.', 'Diego M.'];

    return Stack(
      children: [
        // Background image + veil
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.75)),
        ),

        // Centered content card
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Text(
                        'Existing: $carpoolName',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),

                      // Car name
                      Text(
                        carName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),

                      _SectionTitle('Driver'),
                      _BulletLine(driver),

                      const SizedBox(height: 10),
                      _SectionTitle('Riders'),
                      for (final p in passengers) _BulletLine(p),

                      const SizedBox(height: 10),
                      _SectionTitle('Self drivers'),
                      if (selfDrivers.isEmpty)
                        _BulletLine('—')
                      else
                        for (final s in selfDrivers) _BulletLine(s),

                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 8),

                      // Send waiver checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: _sendWaiver,
                            onChanged: (v) =>
                                setState(() => _sendWaiver = v ?? false),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Send waiver',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Buttons (no-op for now)
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black87,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            // TODO: implement notify
                          },
                          child: const Text(
                            'Notify',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            side: const BorderSide(color: Colors.black54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            // TODO: implement download
                          },
                          child: const Text(
                            'Download',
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
      ],
    );
  }
}

/* --- Small helpers --- */

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w700, color: Colors.black87),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: Colors.black87)),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
