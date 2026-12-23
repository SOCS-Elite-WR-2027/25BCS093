import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notebook_entry.dart';
import '../../state/app_state.dart';
import '../../widgets/section_title.dart';

class DigitalLabNotebookScreen extends StatefulWidget {
  final bool embedded;
  const DigitalLabNotebookScreen({super.key, this.embedded = false});

  @override
  State<DigitalLabNotebookScreen> createState() => _DigitalLabNotebookScreenState();
}

class _DigitalLabNotebookScreenState extends State<DigitalLabNotebookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _experimentController = TextEditingController();
  final _observationController = TextEditingController();
  final _conclusionController = TextEditingController();
  String? _editingId;

  @override
  void dispose() {
    _experimentController.dispose();
    _observationController.dispose();
    _conclusionController.dispose();
    super.dispose();
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _experimentController.clear();
      _observationController.clear();
      _conclusionController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final now = DateTime.now();
    if (_editingId == null) {
      final entry = NotebookEntry(
        id: now.millisecondsSinceEpoch.toString(),
        experimentName: _experimentController.text.trim(),
        observation: _observationController.text.trim(),
        conclusion: _conclusionController.text.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await state.addNotebookEntry(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Observation saved.')));
      }
    } else {
      final existing = state.notebookEntries.firstWhere((e) => e.id == _editingId);
      await state.updateNotebookEntry(existing.copyWith(
        experimentName: _experimentController.text.trim(),
        observation: _observationController.text.trim(),
        conclusion: _conclusionController.text.trim(),
        updatedAt: now,
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Observation updated.')));
      }
    }
    _clearForm();
  }

  void _startEdit(NotebookEntry entry) {
    setState(() {
      _editingId = entry.id;
      _experimentController.text = entry.experimentName;
      _observationController.text = entry.observation;
      _conclusionController.text = entry.conclusion;
    });
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This observation will be removed from your notebook.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<AppState>().deleteNotebookEntry(id);
    if (_editingId == id) _clearForm();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Observation deleted.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<AppState>().notebookEntries;
    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle(
          title: 'Digital Lab Notebook',
          subtitle: 'Record what you observed and learned.',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_editingId == null ? 'New observation' : 'Edit observation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _experimentController,
                    decoration: const InputDecoration(labelText: 'Experiment name', prefixIcon: Icon(Icons.science_outlined)),
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter an experiment name.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _observationController,
                    decoration: const InputDecoration(labelText: 'What did you observe?', prefixIcon: Icon(Icons.visibility_outlined), alignLabelWithHint: true),
                    minLines: 3,
                    maxLines: 5,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your observation.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _conclusionController,
                    decoration: const InputDecoration(labelText: 'Conclusion / what I learned', prefixIcon: Icon(Icons.lightbulb_outline), alignLabelWithHint: true),
                    minLines: 2,
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a conclusion.' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _save,
                          icon: Icon(_editingId == null ? Icons.save : Icons.check),
                          label: Text(_editingId == null ? 'Save observation' : 'Update observation'),
                        ),
                      ),
                      if (_editingId != null) ...[
                        const SizedBox(width: 12),
                        OutlinedButton(onPressed: _clearForm, child: const Text('Cancel')),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Saved observations (${entries.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.note_alt_outlined, size: 48, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 12),
                  const Text('No notes yet. After an experiment, write what you observed here.'),
                ],
              ),
            ),
          )
        else
          ...entries.map((entry) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(entry.experimentName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => _startEdit(entry),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => _delete(entry.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      Text(
                        'Updated: ${entry.updatedAt.toLocal().toString().split('.').first}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Text('Observation', style: Theme.of(context).textTheme.labelLarge),
                      Text(entry.observation),
                      const SizedBox(height: 8),
                      Text('Conclusion', style: Theme.of(context).textTheme.labelLarge),
                      Text(entry.conclusion),
                    ],
                  ),
                ),
              )),
      ],
    );

    if (widget.embedded) return SafeArea(child: body);
    return Scaffold(appBar: AppBar(title: const Text('Digital Lab Notebook')), body: SafeArea(child: body));
  }
}
