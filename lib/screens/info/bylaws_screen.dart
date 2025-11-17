import 'package:flutter/material.dart';
import '../../shell/app_scaffold.dart';
import '../../shell/navigation.dart';

class BylawsScreen extends StatefulWidget {
  const BylawsScreen({super.key});

  @override
  State<BylawsScreen> createState() => _BylawsScreenState();
}

class _BylawsScreenState extends State<BylawsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late String _bylawsText;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _bylawsText = _sampleBylaws; // replace with your bylaws content later
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffold(
      currentTab: NavTab.info,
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
                  child: Material(
                    color: Colors.white,
                    elevation: 3,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Bylaws',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Search bar
                          TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Search bylaws...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              filled: true,
                              fillColor: const Color(0xFFF3F3F3),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                const BorderSide(color: Colors.black12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                const BorderSide(color: Colors.black12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Colors.black87, width: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Scrollable bylaws
                          Expanded(
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              child: _buildHighlightedText(context),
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

  Widget _buildHighlightedText(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return Text(
        _bylawsText,
        style: textTheme.bodyMedium
            ?.copyWith(color: Colors.black87, height: 1.5),
      );
    }

    final spans = <TextSpan>[];
    final textLower = _bylawsText.toLowerCase();
    int start = 0;
    while (true) {
      final index = textLower.indexOf(query, start);
      if (index < 0) {
        spans.add(TextSpan(
          text: _bylawsText.substring(start),
          style: textTheme.bodyMedium
              ?.copyWith(color: Colors.black87, height: 1.5),
        ));
        break;
      }
      // normal text before match
      spans.add(TextSpan(
        text: _bylawsText.substring(start, index),
        style:
        textTheme.bodyMedium?.copyWith(color: Colors.black87, height: 1.5),
      ));
      // highlighted match
      spans.add(TextSpan(
        text: _bylawsText.substring(index, index + query.length),
        style: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          backgroundColor: Colors.black87,
          fontWeight: FontWeight.w700,
          height: 1.5,
        ),
      ));
      start = index + query.length;
    }

    return RichText(text: TextSpan(children: spans));
  }
}

const _sampleBylaws = '''
ARTICLE I — NAME AND PURPOSE

Section 1. Name
The name of this organization shall be [Your Club Name].

Section 2. Purpose
The purpose of this organization is to provide a space for students to collaborate, learn, and engage in professional and community activities.

ARTICLE II — MEMBERSHIP

Section 1. Eligibility
Membership is open to all currently enrolled students of [University Name].

Section 2. Active Membership
Active members must attend at least 50% of meetings each semester and participate in one event per semester.

ARTICLE III — OFFICERS

Section 1. Officer Roles
President, Vice President, Treasurer, and Secretary.

Section 2. Duties
Officers are responsible for ensuring all club activities align with university policy.

(Continue your bylaws here...)
ARTICLE I — NAME AND PURPOSE

Section 1. Name
The name of this organization shall be [Your Club Name].

Section 2. Purpose
The purpose of this organization is to provide a space for students to collaborate, learn, and engage in professional and community activities.

ARTICLE II — MEMBERSHIP

Section 1. Eligibility
Membership is open to all currently enrolled students of [University Name].

Section 2. Active Membership
Active members must attend at least 50% of meetings each semester and participate in one event per semester.

ARTICLE III — OFFICERS

Section 1. Officer Roles
President, Vice President, Treasurer, and Secretary.

Section 2. Duties
Officers are responsible for ensuring all club activities align with university policy.

(Continue your bylaws here...)
''';
