import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class ChemistryScreen extends StatefulWidget {
  const ChemistryScreen({super.key});

  @override
  State<ChemistryScreen> createState() => _ChemistryScreenState();
}

class _ChemReaction {
  final String id;
  final String name;
  final List<String> materials;
  final String result;
  final String observation;
  final String explanation;
  final List<String> safety;
  final Color color;
  final IconData icon;

  const _ChemReaction({
    required this.id,
    required this.name,
    required this.materials,
    required this.result,
    required this.observation,
    required this.explanation,
    required this.safety,
    required this.color,
    required this.icon,
  });
}

class _ChemistryScreenState extends State<ChemistryScreen> {
  final List<_ChemReaction> _reactions = const [
    _ChemReaction(
      id: 'vinegar_baking_soda',
      name: 'Vinegar + Baking Soda',
      materials: ['Vinegar', 'Baking Soda'],
      result: 'Fizzing bubbles appear!',
      observation: 'You see bubbles and hear fizzing as gas is released.',
      explanation:
          'Vinegar (an acid) reacts with baking soda (a base) to make carbon dioxide gas. The bubbles are carbon dioxide escaping.',
      safety: [
        'Wear safety goggles in a real lab.',
        'Do not taste chemicals.',
        'Ask an adult/teacher before trying real experiments.',
      ],
      color: Colors.orange,
      icon: Icons.bubble_chart,
    ),
    _ChemReaction(
      id: 'milk_vinegar',
      name: 'Milk + Vinegar',
      materials: ['Milk', 'Vinegar'],
      result: 'Curds form in the milk.',
      observation: 'The milk separates into lumpy curds and liquid whey.',
      explanation:
          'The acid in vinegar makes milk proteins clump together. This is a simple example of a chemical change called curdling.',
      safety: [
        'Do not drink the mixture.',
        'Wash hands after handling materials.',
        'Use clean containers in a real lab.',
      ],
      color: Colors.blueGrey,
      icon: Icons.science,
    ),
    _ChemReaction(
      id: 'cabbage_lemon',
      name: 'Red Cabbage Indicator + Lemon Juice',
      materials: ['Red Cabbage Indicator', 'Lemon Juice'],
      result: 'The color changes to pink/red!',
      observation: 'The purple indicator turns pink or red when lemon juice is added.',
      explanation:
          'Red cabbage juice is a natural pH indicator. Lemon juice is acidic, so it changes the indicator color toward pink/red.',
      safety: [
        'Avoid getting lemon juice in eyes.',
        'Do not mix unknown household chemicals.',
        'Clean spills right away.',
      ],
      color: Colors.pink,
      icon: Icons.palette,
    ),
    _ChemReaction(
      id: 'oil_water',
      name: 'Oil + Water',
      materials: ['Oil', 'Water'],
      result: 'They do not mix.',
      observation: 'Oil floats on top of water and forms separate layers.',
      explanation:
          'Oil and water do not mix well because water molecules attract each other more strongly than they attract oil. Oil is also less dense, so it floats.',
      safety: [
        'Clean up spills to avoid slipping.',
        'Do not pour oil down sinks in large amounts.',
        'Handle glass containers carefully.',
      ],
      color: Colors.amber,
      icon: Icons.water_drop,
    ),
  ];

  String? _materialA;
  String? _materialB;
  _ChemReaction? _selectedReaction;
  bool _mixed = false;
  String _message = 'Select two materials and tap "Mix Materials".';

  List<String> get _allMaterials {
    final set = <String>{};
    for (final r in _reactions) {
      set.addAll(r.materials);
    }
    final list = set.toList()..sort();
    return list;
  }

  void _mix() {
    if (_materialA == null || _materialB == null) {
      setState(() {
        _mixed = false;
        _selectedReaction = null;
        _message = 'Please select both Material A and Material B.';
      });
      return;
    }
    if (_materialA == _materialB) {
      setState(() {
        _mixed = false;
        _selectedReaction = null;
        _message = 'Choose two different materials to see a reaction.';
      });
      return;
    }

    _ChemReaction? found;
    for (final r in _reactions) {
      final m = r.materials.toSet();
      if (m.contains(_materialA) && m.contains(_materialB) && m.length == 2) {
        found = r;
        break;
      }
    }

    setState(() {
      _mixed = true;
      _selectedReaction = found;
      _message = found == null
          ? 'No reaction simulated for this pair. Try a suggested combination.'
          : found.result;
    });

    final state = context.read<AppState>();
    state.markExperimentStarted('chemistry');
    if (found != null) {
      state.setFlag('chemistry_last', found.id);
      state.markExperimentCompleted('chemistry');
    }
  }

  void _reset() {
    setState(() {
      _materialA = null;
      _materialB = null;
      _selectedReaction = null;
      _mixed = false;
      _message = 'Select two materials and tap "Mix Materials".';
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().markExperimentStarted('chemistry');
    });
  }

  @override
  Widget build(BuildContext context) {
    final materials = _allMaterials;
    final reaction = _selectedReaction;
    return Scaffold(
      appBar: AppBar(title: const Text('Chemistry Experiments')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Virtual chemistry lab: choose materials, mix them safely, and learn what happens. This is a simulation for learning.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Choose materials', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _materialA,
            decoration: const InputDecoration(labelText: 'Material A', prefixIcon: Icon(Icons.science_outlined)),
            items: materials.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (v) => setState(() => _materialA = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _materialB,
            decoration: const InputDecoration(labelText: 'Material B', prefixIcon: Icon(Icons.science)),
            items: materials.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (v) => setState(() => _materialB = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _mix,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Mix Materials'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('Reset')),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        reaction != null ? Icons.check_circle : Icons.info_outline,
                        color: reaction != null ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text('Result', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (reaction?.color ?? Colors.blueGrey).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(reaction?.icon ?? Icons.science_outlined, color: reaction?.color ?? Colors.blueGrey, size: 36),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_message, style: Theme.of(context).textTheme.bodyLarge)),
                      ],
                    ),
                  ),
                  if (_mixed && reaction != null) ...[
                    const SizedBox(height: 14),
                    Text('Observation', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(reaction.observation),
                    const SizedBox(height: 12),
                    Text('Science explanation', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(reaction.explanation),
                    const SizedBox(height: 12),
                    Text('Safety instructions', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ...reaction.safety.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.health_and_safety, size: 18, color: Colors.teal),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s)),
                            ],
                          ),
                        )),
                  ],
                  if (_mixed && reaction == null) ...[
                    const SizedBox(height: 12),
                    Text('Try one of these combinations:', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ..._reactions.map((r) => Text('• ${r.materials.join(" + ")}')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Suggested experiments', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._reactions.map((r) => Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: r.color.withValues(alpha: 0.15), child: Icon(r.icon, color: r.color)),
                  title: Text(r.name),
                  subtitle: Text(r.materials.join(' + ')),
                  trailing: const Icon(Icons.touch_app_outlined),
                  onTap: () {
                    setState(() {
                      _materialA = r.materials[0];
                      _materialB = r.materials[1];
                    });
                    _mix();
                  },
                ),
              )),
        ],
      ),
    );
  }
}
