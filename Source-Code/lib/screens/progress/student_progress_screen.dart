import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/experiment_data.dart';
import '../../state/app_state.dart';
import '../../widgets/section_title.dart';

class StudentProgressScreen extends StatelessWidget {
  final bool embedded;
  const StudentProgressScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final experiments = state.experiments;
    final completed = experiments.where((e) => e.status.name == 'completed').length;
    final quiz = state.latestQuizResult;
    final total = experiments.length;
    final percent = total == 0 ? 0.0 : completed / total;

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(title: 'My Progress', subtitle: 'See how your science learning is going.'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overall progress', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: percent, minHeight: 12, borderRadius: BorderRadius.circular(8)),
                const SizedBox(height: 8),
                Text('$completed of $total experiments completed (${(percent * 100).round()}%)'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _MetricCard(icon: Icons.check_circle, color: Colors.green, label: 'Completed', value: '$completed')),
            const SizedBox(width: 12),
            Expanded(child: _MetricCard(icon: Icons.menu_book, color: Colors.blue, label: 'Notes', value: '${state.notebookEntries.length}')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.quiz,
                color: Colors.orange,
                label: 'Quiz best/latest',
                value: quiz == null ? '-' : '${quiz.score}/${quiz.total}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _MetricCard(icon: Icons.science, color: Colors.teal, label: 'Available', value: '$total')),
          ],
        ),
        const SizedBox(height: 16),
        Text('Experiment status', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...experiments.map((e) {
          final done = e.status.name == 'completed';
          return Card(
            child: ListTile(
              leading: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? Colors.green : Colors.grey),
              title: Text(e.title),
              subtitle: Text(done ? 'Completed' : (e.status.name == 'inProgress' ? 'In progress' : 'Not started')),
              trailing: Text(e.category),
            ),
          );
        }),
        const SizedBox(height: 8),
        if (quiz != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events, color: Colors.amber),
              title: const Text('Latest quiz result'),
              subtitle: Text('${quiz.topic} • ${quiz.takenAt.toLocal().toString().split('.').first}'),
              trailing: Text('${quiz.score}/${quiz.total}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        else
          Card(
            child: ListTile(
              leading: const Icon(Icons.quiz_outlined),
              title: const Text('No quiz taken yet'),
              subtitle: const Text('Take the quiz to test your learning.'),
              trailing: FilledButton.tonal(
                onPressed: () => Navigator.pushNamed(context, '/quiz'),
                child: const Text('Take quiz'),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              completed == total && total > 0
                  ? 'Amazing work! You completed all available experiments.'
                  : 'Keep going! Try the next experiment and record your observations in the notebook.',
            ),
          ),
        ),
      ],
    );

    if (embedded) return SafeArea(child: body);
    return Scaffold(appBar: AppBar(title: const Text('My Progress')), body: SafeArea(child: body));
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _MetricCard({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
