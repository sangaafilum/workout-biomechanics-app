import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';

class ProFeatureBadge extends StatelessWidget {
  const ProFeatureBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF8B5CF6)]),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );
  }
}

class ProGate extends StatelessWidget {
  final Widget child;
  final String featureName;

  const ProGate({super.key, required this.child, required this.featureName});

  static void showUpgradeDialog(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16181D),
        title: const Row(
          children: [
            ProFeatureBadge(),
            SizedBox(width: 8),
            Text('BioFit Pro'),
          ],
        ),
        content: Text(
          '$featureName is part of BioFit Pro.\n\nUnlock 104-week periodization, 7-day shopping lists, barcode/OCR scanner, smartwatch sync, and unlimited custom programs.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
            onPressed: () {
              AppState.instance.setPro(true);
              Navigator.pop(ctx);
            },
            child: const Text('Enable Pro (Test)'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppState.instance.isPro) return child;
    return GestureDetector(
      onTap: () => showUpgradeDialog(context, featureName),
      child: AbsorbPointer(child: child),
    );
  }
}

