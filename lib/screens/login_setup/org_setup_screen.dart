import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

// Navigates to the invites step
import 'org_setup_invites_screen.dart';

class OrgSetupScreen extends StatefulWidget {
  const OrgSetupScreen({super.key});

  @override
  State<OrgSetupScreen> createState() => _OrgSetupScreenState();
}

class _OrgSetupScreenState extends State<OrgSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Pickers
  final _imagePicker = ImagePicker();

  XFile? _logo;
  PlatformFile? _rosterFile;
  PlatformFile? _bylawsFile;

  // Org type dropdown (13 placeholder options)
  final List<String> _orgTypes = const [
    'Type 1',
    'Type 2',
    'Type 3',
    'Type 4',
    'Type 5',
    'Type 6',
    'Type 7',
    'Type 8',
    'Type 9',
    'Type 10',
    'Type 11',
    'Type 12',
    'Type 13',
  ];
  String? _selectedOrgType;

  // Numbers
  final _goalCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _goalCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final img = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() => _logo = img);
    }
  }

  Future<void> _pickRoster() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'xls', 'pdf'],
      withData: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _rosterFile = result.files.first);
    }
  }

  Future<void> _pickBylaws() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _bylawsFile = result.files.first);
    }
  }

  /// Money validation with a secret bypass: typing -4444 is always valid.
  String? _validateMoney(String? v) {
    final text = (v ?? '').trim();

    // BYPASS: if the user types -4444, skip normal validation
    if (text == '-4444') return null;

    if (text.isEmpty) return 'Required';
    final value = double.tryParse(text.replaceAll(',', ''));
    if (value == null) return 'Enter a valid number';
    if (value < 0) return 'Cannot be negative';
    return null;
  }

  Future<void> _onNext() async {
    // BYPASS: if fundraising goal is -4444, go straight to invites (skip all checks)
    if (_goalCtrl.text.trim() == '-4444') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OrgSetupInvitesScreen()),
      );
      return;
    }

    // Normal validation
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    // Require all uploads & type
    if (_logo == null) {
      _toast('Please upload your organization logo.');
      return;
    }
    if (_rosterFile == null) {
      _toast('Please upload your roster file.');
      return;
    }
    if (_bylawsFile == null) {
      _toast('Please upload your bylaws file.');
      return;
    }
    if (_selectedOrgType == null) {
      _toast('Please select an organization type.');
      return;
    }

    setState(() => _saving = true);
    try {
      // ---- TODO: Save the data to your storage/backend ----
      final payload = {
        'logoPath': _logo!.path,
        'rosterPath': _rosterFile?.path,
        'bylawsPath': _bylawsFile?.path,
        'orgType': _selectedOrgType,
        'goal': double.parse(_goalCtrl.text.replaceAll(',', '')),
        'balance': double.parse(_balanceCtrl.text.replaceAll(',', '')),
      };
      // TODO: await yourRepository.saveOrgSetup(payload);
      await Future.delayed(const Duration(milliseconds: 600)); // mock save

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OrgSetupInvitesScreen()),
      );
    } catch (e) {
      _toast('Failed to save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // Standalone setup screen (no bottom nav)
      body: Stack(
        children: [
          // Background like other pages
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Material(
                  color: Colors.white,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Title
                            Text(
                              'Organization Setup',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Logo picker (shows in a circle)
                            Text(
                              'Logo',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.black12,
                                  backgroundImage: _logo != null
                                      ? FileImage(File(_logo!.path))
                                      : null,
                                  child: _logo == null
                                      ? const Icon(Icons.image_rounded, color: Colors.black54)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: _pickLogo,
                                  icon: const Icon(Icons.upload_rounded),
                                  label: const Text('Upload logo'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black87,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Roster upload
                            Text(
                              'Roster',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _FileRow(
                              fileName: _rosterFile?.name,
                              onPick: _pickRoster,
                              buttonText: 'Upload roster',
                            ),

                            const SizedBox(height: 18),

                            // Bylaws upload
                            Text(
                              'Bylaws',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _FileRow(
                              fileName: _bylawsFile?.name,
                              onPick: _pickBylaws,
                              buttonText: 'Upload bylaws',
                            ),

                            const SizedBox(height: 18),

                            // Org type
                            Text(
                              'Organization Type',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedOrgType,
                              items: _orgTypes
                                  .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => _selectedOrgType = v),
                              decoration: _inputDecoration('Select a type'),
                              validator: (v) =>
                              v == null ? 'Please select a type' : null,
                            ),

                            const SizedBox(height: 18),

                            // Numbers row
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _goalCtrl,
                                    keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                    decoration:
                                    _inputDecoration('Fundraising goal'),
                                    validator: _validateMoney,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _balanceCtrl,
                                    keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                    decoration:
                                    _inputDecoration('Current balance'),
                                    validator: _validateMoney,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // Next button
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _saving ? null : _onNext,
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
                                    valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                                    : const Text(
                                  'Next',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700),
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
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.onPick,
    required this.buttonText,
    this.fileName,
  });

  final VoidCallback onPick;
  final String buttonText;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              fileName ?? 'No file selected',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fileName == null ? Colors.black45 : Colors.black87,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.upload_file_rounded),
          label: Text(buttonText),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black87,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}
