import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/app_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About VirtualLab Jr.')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          const Center(child: AppLogo(size: 96)),
          const SizedBox(height: 16),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.appTagline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          _InfoCard(
            icon: Icons.info_outline,
            title: 'What is VirtualLab Jr.?',
            body:
                'VirtualLab Jr. is an interactive virtual science laboratory for school students. It helps students explore science experiments digitally in a safe, simple, and fun way.',
          ),
          _InfoCard(
            icon: Icons.people_outline,
            title: 'Who is it for?',
            body: 'School students, especially students learning basic science concepts.',
          ),
          _InfoCard(
            icon: Icons.science_outlined,
            title: 'What can you do?',
            body:
                '• Build a virtual electrical circuit\n• Try safe chemistry reaction simulations\n• Observe how water and sunlight affect plant growth\n• Record observations in a digital lab notebook\n• Take quizzes and track learning progress',
          ),
          _InfoCard(
            icon: Icons.health_and_safety_outlined,
            title: 'Safety note',
            body:
                'This app uses simulated experiments for learning. Real laboratory experiments should only be done with a teacher, proper equipment, and safety rules.',
          ),
          _InfoCard(
            icon: Icons.offline_bolt_outlined,
            title: 'Offline friendly',
            body: 'Your notebook entries and progress are saved on your device so you can learn offline.',
          ),
          const SizedBox(height: 8),
          Text('Version 1.0.0', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _InfoCard({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
