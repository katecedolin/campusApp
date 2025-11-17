import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';
import 'that_message_screen.dart';

class NewMessageScreen extends StatefulWidget {
  const NewMessageScreen({super.key});

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  final _formKey = GlobalKey<FormState>();

  // Recipients (chips)
  final TextEditingController _toCtrl = TextEditingController();
  final FocusNode _toFocus = FocusNode();
  final List<String> _recipients = [];

  // Subject / body
  final TextEditingController _subjCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();

  void _tryAddRecipient([String? raw]) {
    final text = (raw ?? _toCtrl.text).trim();
    if (text.isEmpty) return;

    // Split by comma/space so you can paste multiple
    final parts = text.split(RegExp(r'[,\s]+')).where((e) => e.isNotEmpty);
    setState(() {
      for (final p in parts) {
        if (!_recipients.contains(p)) _recipients.add(p);
      }
      _toCtrl.clear();
    });
  }

  void _removeRecipient(int index) {
    setState(() => _recipients.removeAt(index));
    _toFocus.requestFocus();
  }

  void _send() {
    if (_recipients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one recipient')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    // TODO: hook up real send
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message sent (mock)')),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ThatMessageScreen(title: 'Vince'), // or any name
      ),
    );

  }

  @override
  void dispose() {
    _toCtrl.dispose();
    _subjCtrl.dispose();
    _bodyCtrl.dispose();
    _toFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.messages,
      title: 'New Message',
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Foreground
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header
                            Text(
                              'Compose',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // To: (chips + input)
                            Text(
                              'To',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _RecipientField(
                              controller: _toCtrl,
                              focusNode: _toFocus,
                              recipients: _recipients,
                              onAdd: _tryAddRecipient,
                              onRemove: _removeRecipient,
                            ),
                            const SizedBox(height: 14),

                            // Subject
                            TextFormField(
                              controller: _subjCtrl,
                              decoration: _inputDecoration('Subject (optional)'),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 12),

                            // Message body
                            Expanded(
                              child: TextFormField(
                                controller: _bodyCtrl,
                                decoration:
                                _inputDecoration('Write a message…'),
                                maxLines: null,
                                expands: true,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Message cannot be empty'
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Actions row
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    // TODO: attach file
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Attach (mock)'),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black87,
                                    side: const BorderSide(
                                        color: Colors.black38),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.attachment_rounded),
                                  label: const Text('Attach'),
                                ),
                                const Spacer(),
                                ElevatedButton.icon(
                                  onPressed: _send,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black87,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon:
                                  const Icon(Icons.send_rounded, size: 20),
                                  label: const Text(
                                    'Send',
                                    style:
                                    TextStyle(fontWeight: FontWeight.w700),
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
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.black.withOpacity(0.04),
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.black26),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.black26),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.black87, width: 1.2),
    ),
  );
}

/* -------------------- Recipient Field (chips + input) -------------------- */

class _RecipientField extends StatelessWidget {
  const _RecipientField({
    required this.controller,
    required this.focusNode,
    required this.recipients,
    required this.onAdd,
    required this.onRemove,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> recipients;
  final void Function([String? raw]) onAdd;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black26),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (int i = 0; i < recipients.length; i++)
            Chip(
              label: Text(recipients[i]),
              backgroundColor: Colors.black.withOpacity(0.06),
              deleteIconColor: Colors.black54,
              onDeleted: () => onRemove(i),
            ),
          SizedBox(
            width: 220,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                hintText: 'Add recipient',
                isDense: true,
                border: InputBorder.none,
              ),
              onSubmitted: (v) => onAdd(v),
              textInputAction: TextInputAction.done,
              onChanged: (v) {
                // Add on comma
                if (v.endsWith(',') || v.endsWith(' ')) {
                  onAdd();
                }
              },
            ),
          ),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
