import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';

class AddRosterScreen extends StatefulWidget {
  const AddRosterScreen({super.key});

  @override
  State<AddRosterScreen> createState() => _AddRosterScreenState();
}

class _AddRosterScreenState extends State<AddRosterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _redIdCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _addToContacts = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _redIdCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      // TODO: send to backend / state management
      // You can also read _addToContacts here.
      Navigator.of(context).pop(); // close for now
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      // This is an Info sub-page, keep the Info tab highlighted
      currentTab: NavTab.info,
      body: Stack(
        children: [
          // Background (same as other pages)
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Foreground form
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24 + kBottomNavigationBarHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Material(
                        color: Colors.white,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'New Member',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                _Field(
                                  label: 'Name',
                                  controller: _nameCtrl,
                                  keyboardType: TextInputType.name,
                                  validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
                                ),
                                const SizedBox(height: 12),

                                _Field(
                                  label: 'RedID',
                                  controller: _redIdCtrl,
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Please enter a RedID' : null,
                                ),
                                const SizedBox(height: 12),

                                _Field(
                                  label: 'Email',
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) return null;
                                    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim());
                                    return ok ? null : 'Enter a valid email';
                                  },
                                ),
                                const SizedBox(height: 8),

                                // "Add to contacts" toggle (only meaningful if email/phone provided)
                                SwitchListTile.adaptive(
                                  value: _addToContacts,
                                  onChanged: (v) => setState(() => _addToContacts = v),
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: Colors.black87,
                                  title: const Text('Add to contacts'),
                                ),
                                const SizedBox(height: 8),

                                _Field(
                                  label: 'Phone number (optional)',
                                  controller: _phoneCtrl,
                                  keyboardType: TextInputType.phone,
                                ),
                                const SizedBox(height: 20),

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
                                    onPressed: _submit,
                                    child: const Text('Submit'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared styled text field (black/white/grey).
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF4F4F4),
        labelStyle: const TextStyle(color: Colors.black87),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
          borderSide: const BorderSide(color: Colors.black87, width: 1.5),
        ),
      ),
    );
  }
}
