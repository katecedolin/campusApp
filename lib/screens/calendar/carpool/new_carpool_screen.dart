import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';


class NewCarpoolScreen extends StatefulWidget {
  const NewCarpoolScreen({super.key});

  @override
  State<NewCarpoolScreen> createState() => _NewCarpoolScreenState();
}

class _NewCarpoolScreenState extends State<NewCarpoolScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _date;
  bool _notify = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    return '${d.month}/${d.day}/${d.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        // Neutral theme in the picker
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Colors.black87,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // TODO: wire up creation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Carpool created')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentTab: NavTab.calendar,
      body: Stack(
        children: [
          // Background image + soft white overlay
          Positioned.fill(
            child: Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.75)),
          ),

          // Scrollable centered form
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final maxW = c.maxWidth > 720 ? 640.0 : c.maxWidth - 24;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxW),
                      child: Material(
                        elevation: 6,
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Title
                                Text(
                                  'New Carpool',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Name
                                TextFormField(
                                  controller: _nameCtrl,
                                  decoration: _decor('Name'),
                                  textInputAction: TextInputAction.next,
                                  validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Please enter a name'
                                      : null,
                                ),
                                const SizedBox(height: 12),

                                // Description
                                TextFormField(
                                  controller: _descCtrl,
                                  decoration: _decor('Event description'),
                                  minLines: 3,
                                  maxLines: 5,
                                  validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Please enter a description'
                                      : null,
                                ),
                                const SizedBox(height: 12),

                                // Event date (picker)
                                GestureDetector(
                                  onTap: _pickDate,
                                  child: AbsorbPointer(
                                    child: TextFormField(
                                      decoration: _decor('Event date').copyWith(
                                        suffixIcon: const Icon(
                                          Icons.calendar_today_rounded,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      controller: TextEditingController(
                                        text: _formatDate(_date),
                                      ),
                                      validator: (_) =>
                                      _date == null ? 'Pick a date' : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Notify members? Yes / No
                                Row(
                                  children: [
                                    Text(
                                      'Notify members?',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: Colors.black87),
                                    ),
                                    const Spacer(),
                                    SegmentedButton<bool>(
                                      segments: const [
                                        ButtonSegment(
                                          value: true,
                                          label: Text('Yes'),
                                        ),
                                        ButtonSegment(
                                          value: false,
                                          label: Text('No'),
                                        ),
                                      ],
                                      selected: {_notify},
                                      onSelectionChanged: (s) {
                                        setState(() => _notify = s.first);
                                      },
                                      style: ButtonStyle(
                                        backgroundColor:
                                        WidgetStateProperty.resolveWith(
                                              (states) => states
                                              .contains(WidgetState.selected)
                                              ? Colors.black87
                                              : const Color(0xFFF5F5F5),
                                        ),
                                        foregroundColor:
                                        WidgetStateProperty.resolveWith(
                                              (states) => states
                                              .contains(WidgetState.selected)
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                        side: WidgetStateProperty.all(
                                          const BorderSide(
                                              color: Colors.black26),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Make button
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 2,
                                    ),
                                    child: const Text(
                                      'Make',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decor(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      hintStyle: const TextStyle(color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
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
        borderSide: const BorderSide(color: Colors.black87, width: 1.6),
      ),
    );
  }
}
