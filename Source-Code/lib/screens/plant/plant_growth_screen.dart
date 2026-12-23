import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class PlantGrowthScreen extends StatefulWidget {
  const PlantGrowthScreen({super.key});

  @override
  State<PlantGrowthScreen> createState() => _PlantGrowthScreenState();
}

class _PlantGrowthScreenState extends State<PlantGrowthScreen> {
  double _water = 50;
  double _sunlight = 50;
  int _day = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      state.markExperimentStarted('plant');
      final w = state.getFlag<num>('plant_water');
      final s = state.getFlag<num>('plant_sunlight');
      final d = state.getFlag<num>('plant_day');
      setState(() {
        _water = (w?.toDouble() ?? 50).clamp(0, 100);
        _sunlight = (s?.toDouble() ?? 50).clamp(0, 100);
        _day = (d?.toInt() ?? 1).clamp(1, 30);
      });
    });
  }

  double get _healthScore {
    final waterScore = 1 - ((_water - 60).abs() / 60);
    final sunScore = 1 - ((_sunlight - 70).abs() / 70);
    return ((waterScore * 0.5 + sunScore * 0.5).clamp(0.0, 1.0));
  }

  String get _stage {
    if (_healthScore < 0.25) return 'Struggling';
    if (_day < 5) return 'Seed';
    if (_day < 10) return 'Sprout';
    if (_day < 18) return 'Young Plant';
    return 'Healthy Plant';
  }

  String get _stageMessage {
    if (_healthScore < 0.25) {
      if (_water < 25) return 'The plant is wilting because it needs more water.';
      if (_water > 85) return 'Too much water can harm roots. The plant looks stressed.';
      if (_sunlight < 25) return 'The plant is pale because it needs more sunlight.';
      return 'Too much heat/sunlight can dry the plant. Balance is important.';
    }
    switch (_stage) {
      case 'Seed':
        return 'The seed is getting ready. With enough water and sunlight, it will sprout.';
      case 'Sprout':
        return 'A small sprout appears! Roots and leaves are starting to grow.';
      case 'Young Plant':
        return 'The plant is growing taller and making food using sunlight.';
      case 'Healthy Plant':
        return 'Great care! The plant is healthy and strong.';
      default:
        return 'Watch how your choices affect growth.';
    }
  }

  Color get _stageColor {
    switch (_stage) {
      case 'Seed':
        return Colors.brown;
      case 'Sprout':
        return Colors.lightGreen;
      case 'Young Plant':
        return Colors.green;
      case 'Healthy Plant':
        return Colors.teal;
      default:
        return Colors.orange;
    }
  }

  double get _plantHeight {
    final base = 40 + (_day * 6);
    return (base * (0.4 + _healthScore * 0.8)).clamp(30, 180);
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    await state.setFlag('plant_water', _water.round());
    await state.setFlag('plant_sunlight', _sunlight.round());
    await state.setFlag('plant_day', _day);
    await state.setFlag('plant_stage', _stage);
    await state.markExperimentStarted('plant');
    if (_day >= 18 && _healthScore >= 0.55) {
      await state.markExperimentCompleted('plant');
    }
  }

  Future<void> _nextDay() async {
    setState(() {
      _day = (_day + 1).clamp(1, 30);
    });
    await _save();
  }

  Future<void> _reset() async {
    setState(() {
      _water = 50;
      _sunlight = 50;
      _day = 1;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Plant Growth Simulator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.primaryContainer.withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Change water and sunlight to see how a plant grows. This simulation shows how living things need the right conditions.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Virtual Plant', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      Chip(label: Text('Day $_day')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 240,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          bottom: 0,
                          left: 20,
                          right: 20,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.brown.shade400,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 40,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            width: 12,
                            height: _plantHeight,
                            decoration: BoxDecoration(
                              color: _healthScore < 0.25 ? Colors.brown.shade700 : Colors.green.shade700,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 40 + _plantHeight - 10,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: _day >= 5 ? 1 : 0.2,
                            child: Icon(
                              _stage == 'Healthy Plant' ? Icons.local_florist : Icons.eco,
                              size: _stage == 'Seed' ? 28 : 56,
                              color: _stageColor,
                            ),
                          ),
                        ),
                        Positioned(top: 10, right: 20, child: Icon(Icons.wb_sunny, color: Colors.amber.withValues(alpha: 0.4 + (_sunlight / 200)), size: 52)),
                        Positioned(top: 20, left: 20, child: Icon(Icons.water_drop, color: Colors.blue.withValues(alpha: 0.3 + (_water / 200)), size: 44)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_stage, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: _stageColor)),
                  const SizedBox(height: 6),
                  Text(_stageMessage, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Controls', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Water: ${_water.round()}%'),
                  Slider(
                    value: _water,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    label: '${_water.round()}%',
                    onChanged: (v) async {
                      setState(() => _water = v);
                      await _save();
                    },
                  ),
                  Text('Sunlight: ${_sunlight.round()}%'),
                  Slider(
                    value: _sunlight,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    label: '${_sunlight.round()}%',
                    onChanged: (v) async {
                      setState(() => _sunlight = v);
                      await _save();
                    },
                  ),
                  Row(
                    children: [
                      Expanded(child: FilledButton.icon(onPressed: _nextDay, icon: const Icon(Icons.skip_next), label: const Text('Next day'))),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('Reset')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What you learn', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('• Plants need water to carry nutrients and stay firm.'),
                  const Text('• Plants need sunlight to make food (photosynthesis).'),
                  const Text('• Too little or too much water/sunlight can harm growth.'),
                  const Text('• Healthy growth happens when conditions are balanced.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
