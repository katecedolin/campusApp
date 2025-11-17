import 'package:flutter/material.dart';
import '../../shell/navigation.dart'; // <-- added for NavTab.home.route

class OrgSetupInvitesScreen extends StatefulWidget {
  const OrgSetupInvitesScreen({super.key});

  @override
  State<OrgSetupInvitesScreen> createState() => _OrgSetupInvitesScreenState();
}

class _OrgSetupInvitesScreenState extends State<OrgSetupInvitesScreen> {
  final _formKey = GlobalKey<FormState>();

  // Dynamic list of editable exec entries
  final List<_ExecControllers> _execs = [
    _ExecControllers(), // start with one row
  ];

  @override
  void dispose() {
    for (final e in _execs) {
      e.dispose();
    }
    super.dispose();
  }

  void _addExec() {
    setState(() => _execs.add(_ExecControllers()));
  }

  void _removeExec(int index) {
    if (_execs.length == 1) return; // keep at least one
    setState(() => _execs.removeAt(index).dispose());
  }

  bool _validSdsu(String email) {
    final e = email.trim().toLowerCase();
    return e.isNotEmpty && e.endsWith('@sdsu.edu');
  }

  void _submit() {
    // Validate all fields
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    // Collect data (stub – save to your backend later)
    final payload = _execs
        .map((e) => {
      'title': e.title.text.trim(),
      'email': e.email.text.trim(),
    })
        .toList();
    // TODO: persist `payload`

    // Go to Home and clear the setup flow from the back stack
    Navigator.of(context).pushNamedAndRemoveUntil(
      NavTab.home.route,
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // Background (same as other pages)
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header card: title
                      Material(
                        color: Colors.white,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          child: Text(
                            'Add Exec Board',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Body card: dynamic list
                      Expanded(
                        child: Material(
                          color: Colors.white,
                          elevation: 3,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                            child: Form(
                              key: _formKey,
                              child: ListView.separated(
                                padding:
                                const EdgeInsets.only(bottom: 16, top: 4),
                                itemCount: _execs.length + 1,
                                separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  if (index == _execs.length) {
                                    // Add button row
                                    return Align(
                                      alignment: Alignment.centerLeft,
                                      child: OutlinedButton.icon(
                                        onPressed: _addExec,
                                        icon: const Icon(Icons.add_rounded),
                                        label:
                                        const Text('Add exec member'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.black87,
                                          side: const BorderSide(
                                              color: Colors.black26),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final row = _execs[index];
                                  return _ExecRow(
                                    index: index,
                                    ctrls: row,
                                    onRemove: () => _removeExec(index),
                                    emailValidator: (v) => _validSdsu(v ?? '')
                                        ? null
                                        : 'Email must end with @sdsu.edu',
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Footer: Back + Submit
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.black87,
                                side:
                                const BorderSide(color: Colors.black26),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Back'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submit, // <-- now submits & goes Home
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black87,
                                foregroundColor: Colors.white,
                                padding:
                                const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Submit'),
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
        ],
      ),
    );
  }
}

/* ---------- Row widget ---------- */

class _ExecRow extends StatelessWidget {
  const _ExecRow({
    required this.index,
    required this.ctrls,
    required this.onRemove,
    required this.emailValidator,
  });

  final int index;
  final _ExecControllers ctrls;
  final VoidCallback onRemove;
  final String? Function(String?) emailValidator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.035),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Exec ${index + 1}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: _canRemove(context) ? 'Remove' : null,
                onPressed: _canRemove(context) ? onRemove : null,
                icon: const Icon(Icons.delete_outline_rounded),
                color: _canRemove(context) ? Colors.black54 : Colors.black26,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: ctrls.title,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Title (e.g., President)'),
            validator: (v) =>
            v == null || v.trim().isEmpty ? 'Enter a title' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: ctrls.email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: _inputDecoration(
                'SDSU Email (must end with @sdsu.edu)'),
            validator: emailValidator,
          ),
        ],
      ),
    );
  }

  bool _canRemove(BuildContext context) {
    // Keep at least one exec row
    return (context
        .findAncestorStateOfType<_OrgSetupInvitesScreenState>()
        ?._execs
        .length ??
        1) >
        1;
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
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
        borderSide:
        const BorderSide(color: Colors.black87, width: 1.2),
      ),
    );
  }
}

/* ---------- Controllers holder ---------- */

class _ExecControllers {
  final TextEditingController title = TextEditingController();
  final TextEditingController email = TextEditingController();

  void dispose() {
    title.dispose();
    email.dispose();
  }
}
