import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class ElectricalCircuitScreen extends StatefulWidget {
  const ElectricalCircuitScreen({super.key});

  @override
  State<ElectricalCircuitScreen> createState() => _ElectricalCircuitScreenState();
}

class _ElectricalCircuitScreenState extends State<ElectricalCircuitScreen> {
  bool _batteryConnected = false;
  bool _bulbConnected = false;
  bool _switchConnected = false;
  bool _switchOn = false;

  bool get _isComplete => _batteryConnected && _bulbConnected && _switchConnected && _switchOn;

  String get _statusMessage {
    if (!_batteryConnected || !_bulbConnected || !_switchConnected) {
      return 'Circuit is incomplete. Connect all components to complete the path.';
    }
    if (!_switchOn) {
      return 'Circuit is complete but switch is OFF. Turn the switch on to light the bulb.';
    }
    return 'Circuit is complete! Current is flowing and the bulb is glowing.';
  }

  Future<void> _markProgress() async {
    final state = context.read<AppState>();
    await state.markExperimentStarted('circuit');
    await state.setFlag('circuit_complete', _isComplete);
    if (_isComplete) {
      await state.markExperimentCompleted('circuit');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Great job! Circuit experiment completed.')),
        );
      }
    }
  }

  void _reset() {
    setState(() {
      _batteryConnected = false;
      _bulbConnected = false;
      _switchConnected = false;
      _switchOn = false;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().markExperimentStarted('circuit');
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Electrical Circuit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _isComplete ? Colors.green.withValues(alpha: 0.12) : scheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _isComplete ? Icons.lightbulb : Icons.lightbulb_outline,
                    color: _isComplete ? Colors.amber : scheme.outline,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isComplete ? 'Bulb is ON' : 'Bulb is OFF',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(_statusMessage),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Build your circuit', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Tap each component to connect it. Then turn the switch ON.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          _componentTile(
            title: 'Battery',
            subtitle: 'Provides electrical energy',
            icon: Icons.battery_full,
            connected: _batteryConnected,
            onChanged: (v) async {
              setState(() => _batteryConnected = v);
              await _markProgress();
            },
          ),
          _componentTile(
            title: 'Wires',
            subtitle: 'Carry current around the circuit',
            icon: Icons.cable,
            connected: _bulbConnected,
            onChanged: (v) async {
              setState(() => _bulbConnected = v);
              await _markProgress();
            },
            label: 'Bulb wires connected',
          ),
          _componentTile(
            title: 'Switch connection',
            subtitle: 'Connect the switch into the circuit path',
            icon: Icons.toggle_on_outlined,
            connected: _switchConnected,
            onChanged: (v) async {
              setState(() => _switchConnected = v);
              await _markProgress();
            },
            label: 'Switch connected',
          ),
          Card(
            child: SwitchListTile(
              secondary: Icon(Icons.power_settings_new, color: _switchOn ? Colors.green : Colors.grey),
              title: const Text('Switch'),
              subtitle: Text(_switchOn ? 'ON - allows current to flow' : 'OFF - breaks the circuit'),
              value: _switchOn,
              onChanged: (v) async {
                setState(() => _switchOn = v);
                await _markProgress();
              },
            ),
          ),
          const SizedBox(height: 16),
          _CircuitDiagram(
            batteryConnected: _batteryConnected,
            bulbConnected: _bulbConnected,
            switchConnected: _switchConnected,
            switchOn: _switchOn,
            isComplete: _isComplete,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What you learn', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('• A circuit needs a power source (battery), a path (wires), and a device (bulb).'),
                  const Text('• The circuit must be complete (closed) for electricity to flow.'),
                  const Text('• A switch controls the circuit by opening or closing the path.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('Reset circuit')),
        ],
      ),
    );
  }

  Widget _componentTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool connected,
    required ValueChanged<bool> onChanged,
    String? label,
  }) {
    return Card(
      child: SwitchListTile(
        secondary: Icon(icon, color: connected ? Colors.green : Colors.grey),
        title: Text(label ?? title),
        subtitle: Text(subtitle),
        value: connected,
        onChanged: onChanged,
      ),
    );
  }
}

class _CircuitDiagram extends StatelessWidget {
  final bool batteryConnected;
  final bool bulbConnected;
  final bool switchConnected;
  final bool switchOn;
  final bool isComplete;

  const _CircuitDiagram({
    required this.batteryConnected,
    required this.bulbConnected,
    required this.switchConnected,
    required this.switchOn,
    required this.isComplete,
  });

  Color _lineColor(bool active) => active ? Colors.green : Colors.grey.shade400;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Circuit diagram', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: Stack(
                children: [
                  Positioned(top: 20, left: 20, right: 20, child: Container(height: 6, color: _lineColor(batteryConnected && bulbConnected))),
                  Positioned(bottom: 20, left: 20, right: 20, child: Container(height: 6, color: _lineColor(batteryConnected && switchConnected))),
                  Positioned(top: 20, left: 20, bottom: 20, child: Container(width: 6, color: _lineColor(batteryConnected))),
                  Positioned(top: 20, right: 20, bottom: 20, child: Container(width: 6, color: _lineColor(bulbConnected && switchConnected))),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(child: _node(Icons.lightbulb, isComplete ? 'Bulb (Glowing)' : 'Bulb', isComplete ? Colors.amber : Colors.grey)),
                  ),
                  Positioned(left: 0, top: 80, child: _node(Icons.battery_full, 'Battery', batteryConnected ? Colors.green : Colors.grey)),
                  Positioned(right: 0, top: 80, child: _node(Icons.cable, 'Wires', bulbConnected ? Colors.green : Colors.grey)),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(child: _node(switchOn ? Icons.toggle_on : Icons.toggle_off, switchConnected ? (switchOn ? 'Switch ON' : 'Switch OFF') : 'Switch disconnected', switchConnected ? (switchOn ? Colors.green : Colors.orange) : Colors.grey)),
                  ),
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isComplete ? Colors.amber.withValues(alpha: 0.25) : Colors.grey.withValues(alpha: 0.08),
                        border: Border.all(color: isComplete ? Colors.amber : Colors.grey.shade300, width: 2),
                      ),
                      child: Icon(isComplete ? Icons.bolt : Icons.power_off, color: isComplete ? Colors.orange : Colors.grey, size: 40),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _node(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(icon, color: color)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          color: Colors.white.withValues(alpha: 0.8),
          child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ),
      ],
    );
  }
}
