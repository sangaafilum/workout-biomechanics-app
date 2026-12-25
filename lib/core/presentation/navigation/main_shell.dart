import 'package:flutter/material.dart';
import '../localization/app_locale.dart';
import '../../../features/home/home_screen.dart';
import '../../../features/knowledge/knowledge_screen.dart';
import '../../../features/nutrition/nutrition_screen.dart';
import '../../../features/progress/progress_screen.dart';
import '../../../features/workout/workout_plan_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    WorkoutPlanScreen(),
    NutritionScreen(),
    ProgressScreen(),
    KnowledgeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_rounded), label: AppStrings.t('nav_home')),
          BottomNavigationBarItem(icon: const Icon(Icons.fitness_center_rounded), label: AppStrings.t('nav_workouts')),
          BottomNavigationBarItem(icon: const Icon(Icons.restaurant_rounded), label: AppStrings.t('nav_nutrition')),
          BottomNavigationBarItem(icon: const Icon(Icons.insights_rounded), label: AppStrings.t('nav_progress')),
          BottomNavigationBarItem(icon: const Icon(Icons.menu_book_rounded), label: AppStrings.t('nav_knowledge')),
        ],
      ),
    );
  }
}
