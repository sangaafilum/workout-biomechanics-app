import 'package:flutter/material.dart';
import '../../core/presentation/navigation/main_shell.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _language = 'ru'; // 'ru' | 'en'
  String _gender = 'male'; // 'male' | 'female'
  String _location = 'gym'; // 'gym' | 'home'
  String _goal = 'hypertrophy'; // 'hypertrophy' | 'fatLoss' | 'balance'

  double _age = 26;
  double _heightCm = 178;
  double _weightKg = 78;
  bool _acceptedDisclaimer = false;

  double get _bmr {
    final base = 10 * _weightKg + 6.25 * _heightCm - 5 * _age;
    return _gender == 'male' ? base + 5 : base - 161;
  }

  double get _targetCalories {
    final tdee = _bmr * 1.55; //    
    switch (_goal) {
      case 'hypertrophy':
        return tdee + 250;
      case 'fatLoss':
        return tdee - 450;
      default:
        return tdee;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRu = _language == 'ru';

    return Scaffold(
      appBar: AppBar(
        title: Text(isRu ? '   ' : 'Profile Setup'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'ru', label: Text('RU')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {_language},
              onSelectionChanged: (v) => setState(() => _language = v.first),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(isRu ? '1.  ' : '1. Gender'),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'male', label: Text(isRu ? ' ' : 'Male')),
              ButtonSegment(value: 'female', label: Text(isRu ? ' ' : 'Female')),
            ],
            selected: {_gender},
            onSelectionChanged: (v) => setState(() => _gender = v.first),
          ),
          const SizedBox(height: 16),
          _buildSectionTitle(isRu ? '2.    ?' : '2. Training Location'),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'gym', label: Text(isRu ? ' ' : 'Gym')),
              ButtonSegment(value: 'home', label: Text(isRu ? ' ' : 'Home')),
            ],
            selected: {_location},
            onSelectionChanged: (v) => setState(() => _location = v.first),
          ),
          const SizedBox(height: 16),
          _buildSectionTitle(isRu ? '3.    ' : '3. Primary Goal'),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'hypertrophy', label: Text(isRu ? ' ' : 'Muscle')),
              ButtonSegment(value: 'fatLoss', label: Text(isRu ? ' ' : 'Fat Loss')),
              ButtonSegment(value: 'balance', label: Text(isRu ? ' ' : 'Balance')),
            ],
            selected: {_goal},
            onSelectionChanged: (v) => setState(() => _goal = v.first),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle(isRu ? '4.    ' : '4. Body Metrics'),
          _buildSlider(isRu ? ' ' : 'Age', _age, 16, 70, (v) => setState(() => _age = v)),
          _buildSlider(isRu ? '  ( )' : 'Height (cm)', _heightCm, 140, 210, (v) => setState(() => _heightCm = v)),
          _buildSlider(isRu ? '  ( )' : 'Weight (kg)', _weightKg, 40, 150, (v) => setState(() => _weightKg = v)),
          const SizedBox(height: 16),
          Card(
            color: AppTheme.primaryColor.withOpacity(0.15),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    isRu ? '       ' : 'Your Daily Target',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_targetCalories.round()} ${isRu ? ' ' : 'kcal'}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Text(
                    'BMR: ${_bmr.round()} ${isRu ? ' ' : 'kcal'}',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppTheme.primaryColor,
            value: _acceptedDisclaimer,
            onChanged: (v) => setState(() => _acceptedDisclaimer = v ?? false),
            title: Text(
              isRu
                  ? 'Я понимаю, что BioFit носит информационный характер и не заменяет консультацию врача.'
                  : 'I understand BioFit is for informational purposes only. Consult a physician before starting.',
              style: const TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: !_acceptedDisclaimer
                ? null
                : () async {
              await AppState.instance.saveProfile(
                gender: _gender,
                location: _location,
                goal: _goal,
                age: _age,
                heightCm: _heightCm,
                weightKg: _weightKg,
              );
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainShell()),
              );
            },
            child: Text(
              isRu ? '   ' : 'Start Training',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 45,
          child: Text('${value.round()}', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
