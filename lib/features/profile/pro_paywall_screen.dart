import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class ProPaywallScreen extends StatefulWidget {
  const ProPaywallScreen({super.key});

  @override
  State<ProPaywallScreen> createState() => _ProPaywallScreenState();
}

class _ProPaywallScreenState extends State<ProPaywallScreen> {
  String _selectedTier = 'yearly';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BioFit Pro')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Unlock Your Full Potential',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            '104-week periodization, 7-day shopping lists, barcode scanner, smartwatch sync, and unlimited custom programs.',
            style: TextStyle(fontSize: 14, color: Color(0xFFA1A1AA)),
          ),
          const SizedBox(height: 20),
          _buildTierTile('monthly', 'Monthly', '\$4.99 / mo', 'Flexible'),
          const SizedBox(height: 10),
          _buildTierTile('yearly', 'Yearly', '\$35.99 / yr', 'Save 40%'),
          const SizedBox(height: 10),
          _buildTierTile('lifetime', 'Lifetime', '\$79.99 once', 'Best Value'),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0B0C0E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                await AppState.instance.setPro(true);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Start 7-Day Free Trial', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierTile(String id, String title, String price, String badge) {
    final selected = _selectedTier == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedTier = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF16181D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppTheme.accentOrange : const Color(0xFF262932), width: selected ? 2 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(badge, style: const TextStyle(fontSize: 12, color: Color(0xFFA78BFA))),
              ],
            ),
            Text(price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
