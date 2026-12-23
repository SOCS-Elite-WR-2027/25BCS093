import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/section_title.dart';
import '../experiments/experiments_screen.dart';
import '../notebook/digital_lab_notebook_screen.dart';
import '../progress/student_progress_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _index = 0;

  void _goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardTab(onOpenTab: _goToTab),
      const ExperimentsScreen(embedded: true),
      const DigitalLabNotebookScreen(embedded: true),
      const StudentProgressScreen(embedded: true),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.science_outlined), selectedIcon: Icon(Icons.science), label: 'Experiments'),
          NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book), label: 'Notebook'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final ValueChanged<int> onOpenTab;
  const _DashboardTab({required this.onOpenTab});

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

  Color _statusColor(BuildContext context, ExperimentStatus status) {
    final scheme = Theme.of(context).colorScheme;
    switch (status) {
      case ExperimentStatus.completed:
        return Colors.green;
      case ExperimentStatus.inProgress:
        return scheme.tertiary;
      case ExperimentStatus.notStarted:
        return scheme.outline;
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
    final completed = experiments.where((e) => e.status == ExperimentStatus.completed).toList();
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [scheme.primaryContainer, scheme.secondaryContainer]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome, Young Scientist! 👋',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(AppConstants.appTagline, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => onOpenTab(1),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start exploring'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  radius: 34,
                  backgroundColor: scheme.primary,
                  child: Icon(Icons.science, color: scheme.onPrimary, size: 36),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Available',
                  value: '${experiments.length}',
                  icon: Icons.science_outlined,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Completed',
                  value: '${completed.length}',
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Learning progress', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: state.progressPercent, minHeight: 10, borderRadius: BorderRadius.circular(8)),
                  const SizedBox(height: 8),
                  Text('${completed.length} of ${experiments.length} experiments completed'),
                ],
              ),
            ),
          ),
          SectionTitle(
            title: 'Available experiments',
            subtitle: 'Try a virtual experiment',
            trailing: TextButton(onPressed: () => onOpenTab(1), child: const Text('See all')),
          ),
          ...experiments.map((e) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(_iconFor(e), color: scheme.primary),
                  ),
                  title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(e.category),
                  trailing: Chip(
                    label: Text(_statusLabel(e.status), style: const TextStyle(fontSize: 11)),
                    side: BorderSide(color: _statusColor(context, e.status)),
                    visualDensity: VisualDensity.compact,
                  ),
                  onTap: () async {
                    await context.read<AppState>().markExperimentStarted(e.id);
                    if (context.mounted) Navigator.pushNamed(context, e.route);
                  },
                ),
              )),
          SectionTitle(title: 'Quick actions', subtitle: 'Jump to a module'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _QuickAction(icon: Icons.quiz_outlined, label: 'Quiz', onTap: () => Navigator.pushNamed(context, AppRoutes.quiz)),
              _QuickAction(icon: Icons.menu_book_outlined, label: 'Notebook', onTap: () => onOpenTab(2)),
              _QuickAction(icon: Icons.insights_outlined, label: 'Progress', onTap: () => onOpenTab(3)),
              _QuickAction(icon: Icons.info_outline, label: 'About', onTap: () => Navigator.pushNamed(context, AppRoutes.about)),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              Text(label),
            ]),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}
