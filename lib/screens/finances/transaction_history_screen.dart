import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';
import 'transaction_details_screen.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.finances,
      body: _TransactionHistoryBody(),
    );
  }
}

class _TransactionHistoryBody extends StatelessWidget {
  const _TransactionHistoryBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock data — replace with your real transactions later
    final txns = <_Txn>[
      _Txn(date: '10/3', title: 'Title — officer', amount: 90),
      _Txn(date: '10/2', title: 'Supplies', amount: 18.49),
      _Txn(date: '10/1', title: 'Fundraiser deposit', amount: 250),
      _Txn(date: '9/30', title: 'Snacks', amount: 27.10),
      _Txn(date: '9/30', title: 'Room booking fee', amount: 40),
      _Txn(date: '9/29', title: 'Title — officer', amount: 90),
    ];

    return Stack(
      children: [
        // Background (same as other pages)
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.75)),
        ),

        // Content
        ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            Text(
              'Transaction history',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Rows
            for (final t in txns) ...[
              _TxnRow(t),
              const SizedBox(height: 10),
            ],

            // leave room above bottom nav/FAB
            const SizedBox(height: 110),
          ],
        ),

        // FAB with a single menu action
        Positioned(
          right: 16,
          bottom: kBottomNavigationBarHeight - 35,
          child: _FabMenu(
            mainColor: Colors.black87,
            onAddTransaction: () {
              // TODO: open "Add transaction" flow
            },
          ),
        ),
      ],
    );
  }
}

class _TxnRow extends StatelessWidget {
  const _TxnRow(this.txn);
  final _Txn txn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TransactionDetailsScreen(),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Date chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  txn.date,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title
              Expanded(
                child: Text(
                  txn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Amount
              Text(
                _fmtAmount(txn.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}

String _fmtAmount(double v) =>
    (v >= 0 ? '\$' : '-\$') + v.abs().toStringAsFixed(2);

/* ---------------- FAB menu (single action) ---------------- */

class _FabMenu extends StatefulWidget {
  const _FabMenu({
    required this.mainColor,
    required this.onAddTransaction,
  });

  final Color mainColor;
  final VoidCallback onAddTransaction;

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
                    icon: Icons.attach_money_rounded,
                    label: 'Add transaction',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                      builder: (_) => const TransactionDetailsScreen(),
                    ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        FloatingActionButton(
          heroTag: 'txnHistoryFab',
          backgroundColor: widget.mainColor,
          foregroundColor: Colors.white,
          onPressed: _toggle,
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0.0, // + to ×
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
              const Icon(Icons.attach_money_rounded, size: 20, color: Colors.black87),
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

/* ---------------- simple model ---------------- */

class _Txn {
  const _Txn({required this.date, required this.title, required this.amount});
  final String date;
  final String title;
  final double amount;
}
