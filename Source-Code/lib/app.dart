import 'package:flutter/material.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'screens/about/about_screen.dart';
import 'screens/chemistry/chemistry_screen.dart';
import 'screens/circuit/electrical_circuit_screen.dart';
import 'screens/experiments/experiments_screen.dart';
import 'screens/home/home_dashboard_screen.dart';
import 'screens/notebook/digital_lab_notebook_screen.dart';
import 'screens/plant/plant_growth_screen.dart';
import 'screens/progress/student_progress_screen.dart';
import 'screens/quiz/quiz_screen.dart';
import 'screens/splash/splash_screen.dart';

class VirtualLabApp extends StatelessWidget {
  const VirtualLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VirtualLab Jr.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.home: (_) => const HomeDashboardScreen(),
        AppRoutes.experiments: (_) => const ExperimentsScreen(),
        AppRoutes.circuit: (_) => const ElectricalCircuitScreen(),
        AppRoutes.chemistry: (_) => const ChemistryScreen(),
        AppRoutes.plant: (_) => const PlantGrowthScreen(),
        AppRoutes.notebook: (_) => const DigitalLabNotebookScreen(),
        AppRoutes.quiz: (_) => const QuizScreen(),
        AppRoutes.progress: (_) => const StudentProgressScreen(),
        AppRoutes.about: (_) => const AboutScreen(),
      },
    );
  }
}
