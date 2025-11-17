import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';

class TextSetupSettingsScreen extends StatefulWidget {
  const TextSetupSettingsScreen({super.key});

  @override
  State<TextSetupSettingsScreen> createState() => _TextSetupSettingsScreenState();
}

class _TextSetupSettingsScreenState extends State<TextSetupSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _authCodeCtrl = TextEditingController();
  final _accountIdCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _authCodeCtrl.dispose();
    _accountIdCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    try {
      // TODO: Save Twilio credentials securely (e.g., encrypted storage or backend)
      final payload = {
        'authCode': _authCodeCtrl.text.trim(),
        'accountId': _accountIdCtrl.text.trim(),
      };

      // Mock saving delay
      await Future.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Twilio settings saved successfully.')),
      );

      Navigator.of(context).maybePop(payload);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      currentTab: NavTab.info,
      title: 'Text Messaging System',
      body: Stack(
        children: [
          // Background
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
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header card
                      Material(
                        color: Colors.white,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          child: Text(
                            'Text Messaging Setup',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Form card
                      Expanded(
                        child: Material(
                          color: Colors.white,
                          elevation: 3,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Enter your Twilio credentials below:',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Account SID
                                  TextFormField(
                                    controller: _accountIdCtrl,
                                    decoration: _inputDecoration(
                                      label: 'Twilio Account SID',
                                      hint: 'e.g., ACxxxxxxxxxxxxxxxxxxxxxx',
                                      icon: Icons.badge_rounded,
                                    ),
                                    validator: (v) {
                                      final text = v?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Enter your Twilio Account SID';
                                      }
                                      if (!text.startsWith('AC')) {
                                        return 'Account SID usually starts with "AC"';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // Auth Token
                                  TextFormField(
                                    controller: _authCodeCtrl,
                                    decoration: _inputDecoration(
                                      label: 'Auth Token',
                                      hint: 'Your Twilio Auth Token',
                                      icon: Icons.lock_outline_rounded,
                                    ),
                                    obscureText: true,
                                    validator: (v) {
                                      final text = v?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Enter your Twilio Auth Token';
                                      }
                                      return null;
                                    },
                                  ),

                                  const Spacer(),

                                  // Save button
                                  SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed: _saving ? null : _saveSettings,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.black87,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 2,
                                      ),
                                      child: _saving
                                          ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(Colors.white),
                                        ),
                                      )
                                          : const Text(
                                        'Save',
                                        style: TextStyle(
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

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.black54),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        borderSide: const BorderSide(color: Colors.black87, width: 1.3),
      ),
    );
  }
}
