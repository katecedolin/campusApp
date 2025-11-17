import 'package:flutter/material.dart';
import '../shell/app_scaffold.dart';
import '../shell/navigation.dart';
import 'messages/new_message_screen.dart';
import 'messages/that_message_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      currentTab: NavTab.messages,
      body: _MessagesRoot(),
    );
  }
}

/// Root with 3 subpages: In-App, Email, Texts.
class _MessagesRoot extends StatefulWidget {
  const _MessagesRoot();

  @override
  State<_MessagesRoot> createState() => _MessagesRootState();
}

class _MessagesRootState extends State<_MessagesRoot> with TickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Segmented tabs wrapper (neutral colors)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black12, // track
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TabBar(
                  controller: _tabs,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  padding: const EdgeInsets.all(4),
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: Colors.black87, // active pill
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white, // active text
                  unselectedLabelColor: Colors.black87,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                  tabs: const [
                    Tab(text: 'Messages'),
                    Tab(text: 'Email'),
                    Tab(text: 'Texts'),
                  ],
                ),
              ),
            ),

            // Search field (neutral)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: _SearchField(
                hint: _tabs.index == 0
                    ? 'Search in-app messages'
                    : _tabs.index == 1
                    ? 'Search emails'
                    : 'Search texts',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _InAppList(query: _query),
                  _EmailList(query: _query),
                  _TextList(query: _query),
                ],
              ),
            ),
            const SizedBox(height: 90),
          ],
        ),

        // FAB with dropdown (black)
        Positioned(
          right: 16,
          bottom: kBottomNavigationBarHeight - 35,
          child: _FabMenu(
            mainColor: Colors.black87,
            tabController: _tabs,
            onNewMessage: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NewMessageScreen()),
              );
            },
            onNewGroupMessage: () {},
            onNewEmail: () {},
            onNewEmailThread: () {},
            onNewSms: () {},
            onNewSmsGroup: () {},
          ),
        ),
      ],
    );
  }
}

/* ---------- FAB with dynamic menu ---------- */

class _FabMenu extends StatefulWidget {
  const _FabMenu({
    required this.mainColor,
    required this.tabController,
    required this.onNewMessage,
    required this.onNewGroupMessage,
    required this.onNewEmail,
    required this.onNewEmailThread,
    required this.onNewSms,
    required this.onNewSmsGroup,
  });

  final Color mainColor;
  final TabController tabController;

  final VoidCallback onNewMessage;
  final VoidCallback onNewGroupMessage;

  final VoidCallback onNewEmail;
  final VoidCallback onNewEmailThread;

  final VoidCallback onNewSms;
  final VoidCallback onNewSmsGroup;

  @override
  State<_FabMenu> createState() => _FabMenuState();
}

class _FabMenuState extends State<_FabMenu> with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  late final Animation<double> _opacity = CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<double> _slide =
  Tween<double>(begin: 12, end: 0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    widget.tabController.addListener(() {
      if (mounted && _open) {
        setState(() => _open = false);
        _c.reverse();
      }
    });
  }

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
    final tab = widget.tabController.index;

    final actions = switch (tab) {
      0 => [
        _Action(Icons.message_rounded, 'New message', widget.onNewMessage),
        _Action(Icons.group_add_rounded, 'New group', widget.onNewGroupMessage),
      ],
      1 => [
        _Action(Icons.mail_rounded, 'New email', widget.onNewEmail),
        _Action(Icons.forum_rounded, 'New thread', widget.onNewEmailThread),
      ],
      _ => [
        _Action(Icons.sms_rounded, 'New SMS', widget.onNewSms),
        _Action(Icons.group_rounded, 'Group SMS', widget.onNewSmsGroup),
      ],
    };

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
                  for (int i = 0; i < actions.length; i++) ...[
                    _MiniAction(
                      icon: actions[i].icon,
                      label: actions[i].label,
                      onTap: () {
                        _toggle();
                        actions[i].onTap();
                      },
                    ),
                    if (i != actions.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
        FloatingActionButton(
          heroTag: 'messagesFab',
          backgroundColor: widget.mainColor, // black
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

class _Action {
  _Action(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      color: Colors.white, // menu chip bg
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
                ' $label ',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------- Search + Tab lists ---------- */

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded, color: Colors.black54),
        filled: true,
        fillColor: Colors.black12, // neutral fill
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Colors.black87, width: 1.5),
        ),
      ),
      style: const TextStyle(color: Colors.black87),
    );
  }
}

/* ---- In-app messages tab ---- */
class _InAppList extends StatelessWidget {
  const _InAppList({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final items = _mockInApp
        .where((t) =>
    t.name.toLowerCase().contains(query.toLowerCase()) ||
        t.last.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemBuilder: (_, i) => _ThreadRow(
          name: items[i].name, last: items[i].last, time: items[i].time, avatar: items[i].avatar),
      separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.5),
      itemCount: items.length,
    );
  }
}

/* ---- Email tab ---- */
class _EmailList extends StatelessWidget {
  const _EmailList({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final items = _mockEmail
        .where((t) =>
    t.name.toLowerCase().contains(query.toLowerCase()) ||
        t.last.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemBuilder: (_, i) => _ThreadRow(
        name: items[i].name,
        last: items[i].last,
        time: items[i].time,
        avatar: items[i].avatar,
        leadingIcon: Icons.mail_outline_rounded,
      ),
      separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.5),
      itemCount: items.length,
    );
  }
}

/* ---- Texts tab ---- */
class _TextList extends StatelessWidget {
  const _TextList({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final items = _mockSms
        .where((t) =>
    t.name.toLowerCase().contains(query.toLowerCase()) ||
        t.last.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemBuilder: (_, i) => _ThreadRow(
        name: items[i].name,
        last: items[i].last,
        time: items[i].time,
        avatar: items[i].avatar,
        leadingIcon: Icons.sms_outlined,
      ),
      separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.5),
      itemCount: items.length,
    );
  }
}

/* ---------- Shared row ---------- */

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({
    required this.name,
    required this.last,
    required this.time,
    this.avatar,
    this.leadingIcon,
  });

  final String name;
  final String last;
  final String time;
  final String? avatar;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nameStyle = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    final subtitleStyle =
    theme.textTheme.bodyMedium?.copyWith(color: Colors.black54, overflow: TextOverflow.ellipsis);

    return InkWell(
      onTap: () {
        // OPEN THREAD DETAIL
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ThatMessageScreen(title: name)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.black26,
              backgroundImage: avatar != null ? NetworkImage(avatar!) : null,
              child: avatar == null
                  ? (leadingIcon != null
                  ? Icon(leadingIcon, color: Colors.white)
                  : Text(
                name.isNotEmpty ? name[0].toUpperCase() : '',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: nameStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(last, style: subtitleStyle, maxLines: 1),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(time, style: theme.textTheme.labelMedium?.copyWith(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

/* ---------- Mock data ---------- */

class _MiniThread {
  _MiniThread(this.name, this.last, this.time, {this.avatar});
  final String name;
  final String last;
  final String time;
  final String? avatar;
}

final _mockInApp = <_MiniThread>[
  _MiniThread('Vince', 'See you there', 'Yesterday'),
  _MiniThread('Caroline', 'Me too!!', 'Yesterday'),
  _MiniThread('Maya', "Coming to Caroline's party…", 'Yesterday'),
  _MiniThread('Chloe', "As long as you don't drink too…", 'Yesterday'),
  _MiniThread('Mel', 'See you on the weekend', '7/18/2015'),
];

final _mockEmail = <_MiniThread>[
  _MiniThread('Registrar', 'Your enrollment is confirmed', 'Mon'),
  _MiniThread('Prof. Lee', 'Syllabus & readings attached', 'Sun'),
  _MiniThread('Library', 'Overdue notice reminder', 'Fri'),
  _MiniThread('Clubs Office', 'Welcome to the Robotics Club!', 'Thu'),
];

final _mockSms = <_MiniThread>[
  _MiniThread('Mom', 'Dinner at 7?', '6:17 PM'),
  _MiniThread('Alex', 'On my way', '5:02 PM'),
  _MiniThread('Sam', 'Gate code is 4210', 'Mon'),
  _MiniThread('Group Chat', 'Meet at the quad', 'Sun'),
];
