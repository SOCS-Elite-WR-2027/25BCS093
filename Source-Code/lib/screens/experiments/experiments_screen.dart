import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/section_title.dart';

class ExperimentsScreen extends StatelessWidget {
  final bool embedded;
  const ExperimentsScreen({super.key, this.embedded = false});

  IconData _iconFor(Experiment e) {
    switch (e.icon) {
      case 'bolt':
        return Icons.bolt;
      case 'science':
        return Icons.science;
      case 'eco':
        return Icons.eco;
      default:
        return Icons.biotech;
    }
  }

  Color _statusColor(ExperimentStatus status) {
    switch (status) {
      case ExperimentStatus.completed:
        return Colors.green;
      case ExperimentStatus.inProgress:
        return Colors.orange;
      case ExperimentStatus.notStarted:
        return Colors.grey;
    }
  }

  String _statusLabel(ExperimentStatus status) {
    switch (status) {
      case ExperimentStatus.completed:
        return 'Completed';
      case ExperimentStatus.inProgress:
        return 'In progress';
      case ExperimentStatus.notStarted:
        return 'Not started';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final experiments = state.experiments;
    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(
          title: 'Virtual Experiments',
          subtitle: 'Choose an experiment and learn by doing.',
        ),
        ...experiments.map((e) => Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await context.read<AppState>().markExperimentStarted(e.id);
                  if (context.mounted) Navigator.pushNamed(context, e.route);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(_iconFor(e), color: Theme.of(context).colorScheme.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(e.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor(e.status).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _statusLabel(e.status),
                                    style: TextStyle(color: _statusColor(e.status), fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(e.category, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Text(e.description),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.tonalIcon(
                                onPressed: () async {
                                  await context.read<AppState>().markExperimentStarted(e.id);
                                  if (context.mounted) Navigator.pushNamed(context, e.route);
                                },
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Open experiment'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )),
        const SizedBox(height: 8),
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: const Text('Take a Quiz'),
            subtitle: const Text('Test what you learned from the experiments.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, AppRoutes.quiz),
          ),
        ),
      ],
    );

    if (embedded) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: const Text('Experiments')),
      body: SafeArea(child: body),
    );
  }
}
