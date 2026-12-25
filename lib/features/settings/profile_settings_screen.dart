import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late String _gender;
  late String _location;
  late String _goal;
  late double _age;
  late double _heightCm;
  late double _weightKg;

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    _gender = state.gender;
    _location = state.location;
    _goal = state.goal;
    _age = state.age;
    _heightCm = state.heightCm;
    _weightKg = state.weightKg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'male', label: Text('Male')),
              ButtonSegment(value: 'female', label: Text('Female')),
            ],
            selected: {_gender},
            onSelectionChanged: (v) => setState(() => _gender = v.first),
          ),
          const SizedBox(height: 16),
          const Text('Training Location', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'gym', label: Text('Gym')),
              ButtonSegment(value: 'home', label: Text('Home')),
            ],
            selected: {_location},
            onSelectionChanged: (v) => setState(() => _location = v.first),
          ),
          const SizedBox(height: 16),
          const Text('Primary Goal', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'hypertrophy', label: Text('Muscle')),
              ButtonSegment(value: 'fatLoss', label: Text('Fat Loss')),
              ButtonSegment(value: 'recomp', label: Text('Cut / Recomp')),
              ButtonSegment(value: 'balance', label: Text('Balance')),
            ],
            selected: {_goal},
            onSelectionChanged: (v) => setState(() => _goal = v.first),
          ),
          const SizedBox(height: 20),
          _buildSlider('Age', _age, 16, 70, (v) => setState(() => _age = v)),
          _buildSlider('Height (cm)', _heightCm, 140, 210, (v) => setState(() => _heightCm = v)),
          _buildSlider('Weight (kg)', _weightKg, 40, 150, (v) => setState(() => _weightKg = v)),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Test Mode: BioFit Pro Active', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Toggle to test Free vs Pro features'),
            activeColor: AppTheme.primaryColor,
            value: AppState.instance.isPro,
            onChanged: (v) async {
              await AppState.instance.setPro(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () async {
              await AppState.instance.saveProfile(
                gender: _gender,
                location: _location,
                goal: _goal,
                age: _age,
                heightCm: _heightCm,
                weightKg: _weightKg,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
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
