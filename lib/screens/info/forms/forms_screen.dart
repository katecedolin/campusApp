import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';
// TODO: create this screen next; we're navigating to it directly.
import 'forms_display_screen.dart';

class FormsScreen extends StatefulWidget {
  const FormsScreen({super.key});

  @override
  State<FormsScreen> createState() => _FormsScreenState();
}

class _FormsScreenState extends State<FormsScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  // --- Mock data: add as many sections/forms as you want ---
  final List<FormSection> _sections = const [
    FormSection(
      title: 'Banking',
      items: [
        FormItem('Gift form'),
        FormItem('Tax form'),
      ],
    ),
    FormSection(
      title: 'Travel',
      items: [
        FormItem('Travel reimbursement'),
        FormItem('Per diem request'),
      ],
    ),
    FormSection(
      title: 'Operations',
      items: [
        FormItem('Event request'),
        FormItem('Room booking request'),
      ],
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterSections(_sections, _query);

    return AppScaffold(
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

          // Foreground
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              child: Column(
                children: [
                  // Search
                  TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search forms',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: const Color(0xFFF3F3F3),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        const BorderSide(color: Colors.black87, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sections + tiles
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, sIdx) {
                        final section = filtered[sIdx];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: _SectionBlock(
                            section: section,
                            onTapForm: (form) {
                              // Direct push to the display screen (no named route)
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FormsDisplayScreen(formName: form.title),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FormSection> _filterSections(List<FormSection> sections, String q) {
    if (q.trim().isEmpty) return sections;
    final lower = q.toLowerCase();
    return sections
        .map((sec) {
      final items = sec.items
          .where((it) => it.title.toLowerCase().contains(lower))
          .toList();
      if (items.isEmpty && !sec.title.toLowerCase().contains(lower)) {
        return null;
      }
      // If the section title itself matches, keep all items; otherwise keep filtered items
      final keepItems = sec.title.toLowerCase().contains(lower)
          ? sec.items
          : items;
      return FormSection(title: sec.title, items: keepItems);
    })
        .whereType<FormSection>()
        .toList();
  }
}

/* ---------- UI pieces ---------- */

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.section,
    required this.onTapForm,
  });

  final FormSection section;
  final ValueChanged<FormItem> onTapForm;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      color: Colors.black87,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(section.title, style: titleStyle),
        const SizedBox(height: 8),
        Column(
          children: [
            for (final item in section.items) ...[
              Material(
                color: Colors.white,
                elevation: 2,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => onTapForm(item),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Colors.black87),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ],
    );
  }
}

/* ---------- Models ---------- */

class FormSection {
  const FormSection({required this.title, required this.items});
  final String title;
  final List<FormItem> items;
}

class FormItem {
  const FormItem(this.title);
  final String title;
}
