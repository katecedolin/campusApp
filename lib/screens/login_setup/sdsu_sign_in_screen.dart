import 'package:flutter/material.dart';

class SDSUSignInScreen extends StatefulWidget {
  const SDSUSignInScreen({super.key});

  @override
  State<SDSUSignInScreen> createState() => _SDSUSignInScreenState();
}

class _SDSUSignInScreenState extends State<SDSUSignInScreen> {
  final _emailCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  final _sdsuEmailRegex =
  RegExp(r'^[a-zA-Z0-9._%+\-]+@sdsu\.edu$', caseSensitive: false);

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => _submitting = true);
    try {
      // TODO: Replace this with your actual Microsoft sign-in flow.
      // Example with msal_flutter:
      //
      // final pca = PublicClientApplication(
      //   configuration: Configuration(
      //     clientId: '<YOUR_AAD_APP_CLIENT_ID>',
      //     authority: 'https://login.microsoftonline.com/<TENANT_ID>',
      //     redirectUri: '<your-app-scheme://auth>',
      //   ),
      // );
      // final result = await pca.acquireTokenInteractive(
      //   scopes: ['User.Read', 'email', 'openid', 'profile'],
      // );
      //
      // Use `result` to proceed into the app.

      await Future.delayed(const Duration(milliseconds: 600)); // mock pause

      if (!mounted) return;
      // On success, navigate to your app's home (or wherever).
      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign-in failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // No bottom nav here; this is a standalone auth screen.
      body: Stack(
        children: [
          // Background image (same as other pages)
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Foreground card
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Material(
                  color: Colors.white,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Sign in',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Use your SDSU email to continue',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Email field
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: 'SDSU email',
                              hintText: 'yourname@sdsu.edu',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                const BorderSide(color: Colors.black26),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                const BorderSide(color: Colors.black26),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Colors.black87, width: 1.3),
                              ),
                              prefixIcon: const Icon(Icons.alternate_email,
                                  color: Colors.black54),
                            ),
                            validator: (v) {
                              final value = (v ?? '').trim();
                              if (value.isEmpty) {
                                return 'Please enter your SDSU email';
                              }
                              if (!_sdsuEmailRegex.hasMatch(value)) {
                                return 'Email must end with @sdsu.edu';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _continue(),
                          ),

                          const SizedBox(height: 16),

                          // Continue button
                          SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _submitting ? null : _continue,
                              icon: _submitting
                                  ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                                  : const Icon(Icons.login_rounded),
                              label: Text(
                                _submitting
                                    ? 'Signing in…'
                                    : 'Continue with Microsoft',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black87,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),
                          // Helper/footnote
                          Text(
                            'We’ll verify your @sdsu.edu account before redirecting you to Microsoft sign-in.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                        ],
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
}
