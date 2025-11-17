import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';

class FormsDisplayScreen extends StatelessWidget {
  const FormsDisplayScreen({
    super.key,
    required this.formName,
    this.pdfAssetPath, // optional: pass an asset later if you add a viewer
  });

  final String formName;
  final String? pdfAssetPath;

  @override
  Widget build(BuildContext context) {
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

          // Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Material(
                    color: Colors.white,
                    elevation: 3,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Page title
                          Text(
                            'Forms',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Form name
                          Text(
                            formName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // “PDF area” placeholder. Swap with a real viewer later.
                          AspectRatio(
                            aspectRatio: 3 / 4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F3F3),
                                border: Border.all(color: Colors.black12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.picture_as_pdf_rounded,
                                        size: 48, color: Colors.black45),
                                    const SizedBox(height: 8),
                                    Text(
                                      pdfAssetPath == null
                                          ? 'PDF preview placeholder'
                                          : 'Preview: $pdfAssetPath',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Action row (no-op for now; easy to wire later)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  // TODO: implement share/print/download actions
                                },
                                icon: const Icon(Icons.download_rounded,
                                    color: Colors.black87),
                                label: const Text(
                                  'Download',
                                  style: TextStyle(color: Colors.black87),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () {
                                  // TODO: implement share
                                },
                                icon: const Icon(Icons.share_rounded,
                                    color: Colors.black87),
                                label: const Text(
                                  'Share',
                                  style: TextStyle(color: Colors.black87),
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
        ],
      ),
    );
  }
}
