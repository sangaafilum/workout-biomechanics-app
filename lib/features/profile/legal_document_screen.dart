import 'package:flutter/material.dart';

class LegalDocumentScreen extends StatelessWidget {
  final String title;
  final String content;

  const LegalDocumentScreen({super.key, required this.title, required this.content});

  static const String privacyPolicyText =
      'BioFit stores all your workout logs, body metrics, and nutrition data locally on your device using SharedPreferences and local storage.\n\n'
      'Camera & Barcode Access: Used solely to scan product barcodes via OpenFoodFacts when you initiate a scan.\n\n'
      'Health Data: Integration with Google Health Connect or Apple HealthKit is strictly opt-in and never sold or shared with third parties.';

  static const String termsOfUseText =
      'BioFit provides fitness, biomechanics, and nutrition guidance for informational and educational purposes only.\n\n'
      'Consult a qualified physician before starting any new exercise program or making significant dietary changes. '
      'You assume full responsibility for your training safety and equipment usage.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          content,
          style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFFE4E4E7)),
        ),
      ),
    );
  }
}
