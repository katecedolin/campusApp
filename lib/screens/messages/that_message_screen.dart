import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';

class ThatMessageScreen extends StatefulWidget {
  const ThatMessageScreen({
    super.key,
    this.title = 'Conversation',
  });

  /// Shown in the AppScaffold title (e.g., a contact’s name)
  final String title;

  @override
  State<ThatMessageScreen> createState() => _ThatMessageScreenState();
}

class _ThatMessageScreenState extends State<ThatMessageScreen> {
  final _messages = <_ChatMessage>[
    _ChatMessage.other('Hey! Are you coming to the meeting today?', DateTime.now().subtract(const Duration(minutes: 47))),
    _ChatMessage.me('Yep, I’ll be there around 3:55.', DateTime.now().subtract(const Duration(minutes: 45))),
    _ChatMessage.other('Perfect. Can you bring the flyers?', DateTime.now().subtract(const Duration(minutes: 42))),
    _ChatMessage.me('Already in my backpack ✅', DateTime.now().subtract(const Duration(minutes: 41))),
    _ChatMessage.other('Legend. See you soon!', DateTime.now().subtract(const Duration(minutes: 40))),
  ];

  final _textCtrl = TextEditingController();
  final _listCtrl = ScrollController();

  /// NEW: Explicit focus node for the input so tapping always shows keyboard.
  final FocusNode _inputFocus = FocusNode();

  @override
  void dispose() {
    _textCtrl.dispose();
    _listCtrl.dispose();
    _inputFocus.dispose(); // dispose the focus node
    super.dispose();
  }

  void _send() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage.me(text, DateTime.now()));
      _textCtrl.clear();
    });

    // Keep the keyboard up and focus in the field after sending.
    _inputFocus.requestFocus();

    // Scroll to bottom (newest)
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_listCtrl.hasClients) {
        _listCtrl.animateTo(
          _listCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.messages,
      title: widget.title,
      body: Stack(
        children: [
          // Background to match the rest of your app
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Chat column
          SafeArea(
            child: Column(
              children: [
                // Messages list
                Expanded(
                  child: ListView.builder(
                    controller: _listCtrl,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    itemCount: _messages.lengthWithSeparators,
                    itemBuilder: (context, i) {
                      final item = _messages.itemAtWithSeparators(i);
                      if (item is _DateSeparator) {
                        return _DateChip(date: item.date);
                      } else {
                        final msg = item as _ChatMessage;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Align(
                            alignment: msg.isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: _Bubble(
                              text: msg.text,
                              isMe: msg.isMe,
                              time: msg.time,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),

                // Composer
                _Composer(
                  controller: _textCtrl,
                  focusNode: _inputFocus, // pass focus node down
                  onSend: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ----------------------- Models & helpers ----------------------- */

class _ChatMessage {
  final String text;
  final DateTime time;
  final bool isMe;

  _ChatMessage(this.text, this.time, this.isMe);

  factory _ChatMessage.me(String text, DateTime time) =>
      _ChatMessage(text, time, true);
  factory _ChatMessage.other(String text, DateTime time) =>
      _ChatMessage(text, time, false);
}

/// Lightweight date separator for grouping
class _DateSeparator {
  final DateTime date;
  const _DateSeparator(this.date);
}

/// Insert date separators when the day changes
extension _WithSeparators on List<_ChatMessage> {
  int get lengthWithSeparators {
    int count = 0;
    DateTime? last;
    for (final m in this) {
      if (last == null ||
          last.year != m.time.year ||
          last.month != m.time.month ||
          last.day != m.time.day) {
        count++; // separator
      }
      count++; // message
      last = m.time;
    }
    return count;
  }

  /// Returns either _DateSeparator or _ChatMessage
  Object itemAtWithSeparators(int index) {
    int i = -1;
    DateTime? last;
    for (final m in this) {
      final needsSep = last == null ||
          last.year != m.time.year ||
          last.month != m.time.month ||
          last.day != m.time.day;
      if (needsSep) {
        i++;
        if (i == index) return _DateSeparator(DateTime(m.time.year, m.time.month, m.time.day));
      }
      i++;
      if (i == index) return m;
      last = m.time;
    }
    throw RangeError.index(index, this);
  }
}

/* ----------------------- UI pieces ----------------------- */

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.isMe,
    required this.time,
  });

  final String text;
  final bool isMe;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final bg = isMe ? Colors.black87 : Colors.white;
    final fg = isMe ? Colors.white : Colors.black87;
    final border = isMe ? null : Border.all(color: Colors.black26);
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isMe ? 18 : 4),
      bottomRight: Radius.circular(isMe ? 4 : 18),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          border: border,
          borderRadius: radius,
          boxShadow: isMe
              ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: fg, height: 1.35),
              ),
              const SizedBox(height: 4),
              Text(
                _fmtTime(time),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isMe ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final text = _fmtDate(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 3,
                offset: Offset(0, 1),
              )
            ],
          ),
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.onSend,
    required this.focusNode, // NEW
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Row(
          children: [
            // Attachment (mock)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              color: Colors.black87,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Attach (mock)')),
                );
              },
            ),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,                  // ensure this field owns focus
                onTap: () => focusNode.requestFocus(), // explicitly request focus on tap
                autofocus: false,
                minLines: 1,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'iMessage',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.black26),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.black26),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide:
                    const BorderSide(color: Colors.black87, width: 1.2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onSend,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: const CircleBorder(),
                elevation: 2,
              ),
              child: const Icon(Icons.arrow_upward_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

/* ----------------------- Utils ----------------------- */

String _fmtTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final ampm = t.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $ampm';
}

String _fmtDate(DateTime d) {
  final months = [
    'Jan','Feb','Mar','Apr','May','Jun',
    'Jul','Aug','Sep','Oct','Nov','Dec'
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}
