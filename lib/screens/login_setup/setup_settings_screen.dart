// lib/screens/settings/setup_settings_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ExecMember {
  final String title;
  final String email;
  const ExecMember({required this.title, required this.email});
}

class SetupSettingsScreen extends StatefulWidget {
  const SetupSettingsScreen({
    super.key,
    this.initialOrgName,
    this.initialOrgType,
    this.initialFundraisingGoal,
    this.initialLogoPath,
    this.initialBylawsPath,
    this.initialRosterPath,
    this.initialExecs = const <ExecMember>[],
    this.orgTypes = const [
      'Type 1','Type 2','Type 3','Type 4','Type 5','Type 6','Type 7',
      'Type 8','Type 9','Type 10','Type 11','Type 12','Type 13',
    ],
  });

  final String? initialOrgName;
  final String? initialOrgType;
  final double? initialFundraisingGoal;
  final String? initialLogoPath;
  final String? initialBylawsPath;
  final String? initialRosterPath;
  final List<ExecMember> initialExecs;
  final List<String> orgTypes;

  @override
  State<SetupSettingsScreen> createState() => _SetupSettingsScreenState();
}

class _SetupSettingsScreenState extends State<SetupSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Pickers
  final _imagePicker = ImagePicker();

  // Stored paths (existing or picked)
  XFile? _newLogoPicked;
  String? _logoPath;
  String? _bylawsPath;
  String? _rosterPath;

  // Fields
  final _orgNameCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  String? _selectedOrgType;

  // Execs (editable list)
  final List<_ExecControllers> _execCtrls = [];

  // Per-field edit toggles
  bool _editOrgName = false;
  bool _editLogo = false;
  bool _editBylaws = false;
  bool _editRoster = false;
  bool _editOrgType = false;
  bool _editGoal = false;
  bool _editExecs = false;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _orgNameCtrl.text = widget.initialOrgName ?? '';
    if (widget.initialFundraisingGoal != null) {
      _goalCtrl.text = widget.initialFundraisingGoal!.toStringAsFixed(2);
    }
    _selectedOrgType = widget.initialOrgType;
    _logoPath = widget.initialLogoPath;
    _bylawsPath = widget.initialBylawsPath;
    _rosterPath = widget.initialRosterPath;

    if (widget.initialExecs.isEmpty) {
      _execCtrls.add(_ExecControllers());
    } else {
      for (final e in widget.initialExecs) {
        _execCtrls.add(_ExecControllers()
          ..title.text = e.title
          ..email.text = e.email);
      }
    }
  }

  @override
  void dispose() {
    _orgNameCtrl.dispose();
    _goalCtrl.dispose();
    for (final e in _execCtrls) {
      e.dispose();
    }
    super.dispose();
  }

  /* --------------------------- Pickers --------------------------- */

  Future<void> _pickLogo() async {
    final img = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        _newLogoPicked = img;
        _logoPath = img.path;
      });
    }
  }

  Future<void> _pickBylaws() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _bylawsPath = result.files.first.path);
    }
  }

  Future<void> _pickRoster() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'xls', 'pdf'],
      withData: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _rosterPath = result.files.first.path);
    }
  }

  /* --------------------------- Execs ----------------------------- */

  void _addExec() => setState(() => _execCtrls.add(_ExecControllers()));
  void _removeExec(int i) {
    if (_execCtrls.length == 1) return;
    setState(() => _execCtrls.removeAt(i).dispose());
  }

  /* ------------------------- Validation -------------------------- */

  String? _validateMoney(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Enter a number (e.g., 2000)';
    final n = double.tryParse(t.replaceAll(',', ''));
    if (n == null) return 'Enter a valid number';
    if (n < 0) return 'Cannot be negative';
    return null;
  }

  String? _validateEmailOptional(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Enter an email';
    if (!t.contains('@')) return 'Enter a valid email';
    return null;
  }

  /* --------------------------- Save ------------------------------ */

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final execs = _execCtrls
          .map((e) => ExecMember(title: e.title.text.trim(), email: e.email.text.trim()))
          .toList();

      final payload = {
        'orgName': _orgNameCtrl.text.trim(),
        'orgType': _selectedOrgType,
        'fundraisingGoal': double.parse(_goalCtrl.text.replaceAll(',', '')),
        'logoPath': _logoPath,
        'bylawsPath': _bylawsPath,
        'rosterPath': _rosterPath,
        'execs': execs.map((e) => {'title': e.title, 'email': e.email}).toList(),
      };

      await Future.delayed(const Duration(milliseconds: 500)); // stub

      if (!mounted) return;
      Navigator.of(context).pop(payload);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /* ---------------------------- UI ------------------------------- */

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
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
                            Text(
                              'Setup Settings',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // ORG NAME
                            _Section(
                              label: 'Organization Name',
                              trailingEdit: _EditIcon(
                                editing: _editOrgName,
                                onTap: () => setState(() => _editOrgName = !_editOrgName),
                              ),
                              child: _editOrgName
                                  ? TextFormField(
                                controller: _orgNameCtrl,
                                textInputAction: TextInputAction.done,
                                decoration: _inputDecoration('Enter organization name'),
                                validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                              )
                                  : _ValueText(_orgNameCtrl.text.isEmpty ? '—' : _orgNameCtrl.text),
                            ),
                            const SizedBox(height: 16),

                            // LOGO
                            _Section(
                              label: 'Logo',
                              trailingEdit: _EditIcon(
                                editing: _editLogo,
                                onTap: () => setState(() => _editLogo = !_editLogo),
                              ),
                              child: _editLogo
                                  ? Row(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.black12,
                                    backgroundImage: _logoPreviewImageProvider(),
                                    child: _logoPath == null
                                        ? const Icon(Icons.image_rounded, color: Colors.black54)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: _pickLogo,
                                    icon: const Icon(Icons.upload_rounded),
                                    label: const Text('Change logo'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                  if (_logoPath != null) ...[
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _fileNameFromPath(_logoPath!),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.black54),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                                  : Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Colors.black12,
                                    backgroundImage: _logoPreviewImageProvider(),
                                    child: _logoPath == null
                                        ? const Icon(Icons.image_rounded, color: Colors.black54)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _ValueText(
                                      _logoPath == null ? 'No logo' : _fileNameFromPath(_logoPath!),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // BYLAWS
                            _Section(
                              label: 'Bylaws',
                              trailingEdit: _EditIcon(
                                editing: _editBylaws,
                                onTap: () => setState(() => _editBylaws = !_editBylaws),
                              ),
                              child: _editBylaws
                                  ? _FileRow(
                                filePath: _bylawsPath,
                                onPick: _pickBylaws,
                                buttonText: _bylawsPath == null ? 'Upload bylaws' : 'Replace bylaws',
                              )
                                  : _ValueText(_bylawsPath == null
                                  ? 'No file'
                                  : _fileNameFromPath(_bylawsPath!)),
                            ),
                            const SizedBox(height: 16),

                            // ROSTER
                            _Section(
                              label: 'Roster',
                              trailingEdit: _EditIcon(
                                editing: _editRoster,
                                onTap: () => setState(() => _editRoster = !_editRoster),
                              ),
                              child: _editRoster
                                  ? _FileRow(
                                filePath: _rosterPath,
                                onPick: _pickRoster,
                                buttonText: _rosterPath == null ? 'Upload roster' : 'Replace roster',
                              )
                                  : _ValueText(_rosterPath == null
                                  ? 'No file'
                                  : _fileNameFromPath(_rosterPath!)),
                            ),
                            const SizedBox(height: 16),

                            // CLUB TYPE
                            _Section(
                              label: 'Club Type',
                              trailingEdit: _EditIcon(
                                editing: _editOrgType,
                                onTap: () => setState(() => _editOrgType = !_editOrgType),
                              ),
                              child: _editOrgType
                                  ? DropdownButtonFormField<String>(
                                value: _selectedOrgType,
                                items: widget.orgTypes
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (v) => setState(() => _selectedOrgType = v),
                                decoration: _inputDecoration('Select a type'),
                                validator: (v) => v == null ? 'Please select a type' : null,
                              )
                                  : _ValueText(_selectedOrgType ?? '—'),
                            ),
                            const SizedBox(height: 16),

                            // GOAL
                            _Section(
                              label: 'Fundraising Goal',
                              trailingEdit: _EditIcon(
                                editing: _editGoal,
                                onTap: () => setState(() => _editGoal = !_editGoal),
                              ),
                              child: _editGoal
                                  ? TextFormField(
                                controller: _goalCtrl,
                                keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                                decoration: _inputDecoration('e.g., 2500'),
                                validator: _validateMoney,
                              )
                                  : _ValueText(_goalCtrl.text.isEmpty ? '—' : _goalCtrl.text),
                            ),
                            const SizedBox(height: 16),

                            // EXECS
                            _Section(
                              label: 'Exec Members',
                              trailingEdit: _EditIcon(
                                editing: _editExecs,
                                onTap: () => setState(() => _editExecs = !_editExecs),
                              ),
                              child: _editExecs
                                  ? Column(
                                children: [
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _execCtrls.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                                    itemBuilder: (context, i) => _ExecRow(
                                      index: i,
                                      ctrls: _execCtrls[i],
                                      onRemove: () => _removeExec(i),
                                      emailValidator: _validateEmailOptional,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: OutlinedButton.icon(
                                      onPressed: _addExec,
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Add exec member'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.black87,
                                        side: const BorderSide(color: Colors.black26),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                                  : (_execCtrls.isEmpty
                                  ? const _ValueText('—')
                                  : Column(
                                children: [
                                  for (final e in _execCtrls)
                                    Padding(
                                      padding:
                                      const EdgeInsets.symmetric(vertical: 6.0),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.person_outline,
                                              color: Colors.black54, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${e.title.text.isEmpty ? 'Untitled' : e.title.text} — ${e.email.text.isEmpty ? 'No email' : e.email.text}',
                                              style: const TextStyle(
                                                color: Colors.black87,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              )),
                            ),

                            const SizedBox(height: 22),

                            // Actions
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.black87,
                                      side: const BorderSide(color: Colors.black26),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _saving ? null : _save,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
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
                                        : const Text('Save changes'),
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

  ImageProvider? _logoPreviewImageProvider() {
    if (_newLogoPicked != null) {
      return FileImage(File(_newLogoPicked!.path));
    }
    if (_logoPath != null) {
      return FileImage(File(_logoPath!));
    }
    return null;
  }

  String _fileNameFromPath(String path) {
    final i = path.replaceAll('\\', '/').lastIndexOf('/');
    if (i == -1) return path;
    return path.substring(i + 1);
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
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

/* ------------------------ Helpers & Widgets --------------------- */

class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.child,
    this.trailingEdit,
  });

  final String label;
  final Widget child;
  final Widget? trailingEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style:
                  theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (trailingEdit != null) trailingEdit!,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _EditIcon extends StatelessWidget {
  const _EditIcon({required this.editing, required this.onTap});
  final bool editing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: editing ? 'Done' : 'Edit',
      onPressed: onTap,
      icon: Icon(editing ? Icons.check_rounded : Icons.edit_rounded,
          color: Colors.black87),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      splashRadius: 18,
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style:
      Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black87),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.onPick,
    required this.buttonText,
    this.filePath,
  });

  final VoidCallback onPick;
  final String buttonText;
  final String? filePath;

  @override
  Widget build(BuildContext context) {
    final fileName =
    (filePath == null || filePath!.isEmpty) ? 'No file selected' : _name(filePath!);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: filePath == null ? Colors.black45 : Colors.black87,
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  String _name(String path) {
    final fixed = path.replaceAll('\\', '/');
    final i = fixed.lastIndexOf('/');
    return i == -1 ? fixed : fixed.substring(i + 1);
  }
}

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
    final canRemove = context
        .findAncestorStateOfType<_SetupSettingsScreenState>()?._execCtrls
        .length !=
        1;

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
                tooltip: canRemove ? 'Remove' : null,
                onPressed: canRemove ? onRemove : null,
                icon: const Icon(Icons.delete_outline_rounded),
                color: canRemove ? Colors.black54 : Colors.black26,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: ctrls.title,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('Title (e.g., President)'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Enter a title' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: ctrls.email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: _inputDecoration('Email (e.g., person@sdsu.edu)'),
            validator: emailValidator,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
}

class _ExecControllers {
  final TextEditingController title = TextEditingController();
  final TextEditingController email = TextEditingController();
  void dispose() {
    title.dispose();
    email.dispose();
  }
}
