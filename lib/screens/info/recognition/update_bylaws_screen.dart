import 'package:flutter/material.dart';
import '../../../shell/app_scaffold.dart';
import '../../../shell/navigation.dart';

class UpdateBylawsScreen extends StatelessWidget {
  const UpdateBylawsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentTab: NavTab.info,
      body: Stack(
        children: [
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
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Update Bylaws',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              '''
ARTICLE I — NAME AND PURPOSE

Section 1. Name  
The name of this organization shall be [Your Club Name].

Section 2. Purpose  
These bylaws can be edited and updated as necessary to reflect organizational changes.

ARTICLE II — UPDATE PROCESS  

Section 1. Procedure  
Proposed amendments shall be submitted in writing to the Executive Board and approved by a majority vote.

Section 2. Record  
The approved changes will be reflected in this document after formal approval.

(Continue your editable bylaws text here...)
                              ''',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.black87, height: 1.5),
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
}
