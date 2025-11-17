import 'package:flutter/material.dart';
import '../shell/app_scaffold.dart';
import '../shell/navigation.dart';
import 'finances/transaction_history_screen.dart';
import 'finances/transaction_details_screen.dart';

class FinancesScreen extends StatelessWidget {
  const FinancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.finances,
      body: _FinancesBody(),
    );
  }
}

class _FinancesBody extends StatelessWidget {
  const _FinancesBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ---- Mock data ----
    const double moneyRaised = 70;
    const double goal = 100;
    const double balance = 50;

    final double fabBottom = kBottomNavigationBarHeight - 35;
    final double bottomReserve = fabBottom + 72;

    return Stack(
      children: [
        // ---- SAME BACKGROUND AS INFO PAGE ----
        Positioned.fill(
          child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.75)),
        ),

        // ---- Foreground content ----
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          child: Column(
            children: [
              // Fundraising
              Expanded(
                flex: 10,
                child: _BigTapTile(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen(),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              // Left texts
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Fundraising',
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'You raised: \$${moneyRaised.toStringAsFixed(0)}',
                                      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.black87),
                                    ),
                                    Text(
                                      'Goal: \$${goal.toStringAsFixed(0)}',
                                      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                              // Black/white donut progress
                              _ProgressDonut(
                                value: (goal <= 0) ? 0 : (moneyRaised / goal),
                                diameter: 150,
                                strokeWidth: 23,
                              ),
                            ],
                          ),
                        ),
                        // See history bottom-right
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'See history →',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Account Balance
              Expanded(
                flex: 8,
                child: _BigTapTile(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen(),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Colors.black12,
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Account Balance',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '\$${balance.toStringAsFixed(0)}',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'See history →',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: bottomReserve),
            ],
          ),
        ),

        // ---- Fixed FAB with upward dropdown menu (black) ----
        Positioned(
          right: 16,
          bottom: kBottomNavigationBarHeight - 35,
          child: _FabMenu(
            mainColor: Colors.black87,
            onAddTransaction: () {
              // TODO: open "add transaction" flow
            },
            onAddFundraiser: () {
              // TODO: open "create fundraiser" flow
            },
          ),
        ),
      ],
    );
  }
}

/// Tappable big tile that looks like a card but expands to fill space.
class _BigTapTile extends StatelessWidget {
  const _BigTapTile({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      color: Colors.white, // enforce white card
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: child,
        ),
      ),
    );
  }
}

/// Circular “donut” progress with % label; value is 0.0–1.0. (Black/white)
class _ProgressDonut extends StatelessWidget {
  const _ProgressDonut({
    required this.value,
    this.diameter = 110,
    this.strokeWidth = 12,
  });

  final double value;
  final double diameter;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final clamped = value.isFinite ? value.clamp(0.0, 1.0) as double : 0.0;
    final percent = (clamped * 100).round();

    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring (light gray)
          SizedBox(
            width: diameter,
            height: diameter,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: strokeWidth,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0x22000000)),
            ),
          ),
          // Progress ring (teal example)
          SizedBox(
            width: diameter,
            height: diameter,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: strokeWidth,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
              backgroundColor: Colors.transparent,
            ),
          ),
          Text(
            '$percent%',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating “speed-dial” style FAB that expands actions upward.
class _FabMenu extends StatefulWidget {
  const _FabMenu({
    required this.mainColor,
    required this.onAddTransaction,
    required this.onAddFundraiser,
  });

  final Color mainColor;
  final VoidCallback onAddTransaction;
  final VoidCallback onAddFundraiser;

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
                  const SizedBox(height: 10),
                  _MiniAction(
                    icon: Icons.volunteer_activism_rounded,
                    label: 'New fundraiser',
                    onTap: () {
                      _toggle();
                      widget.onAddFundraiser();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        FloatingActionButton(
          heroTag: 'financesFab',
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
