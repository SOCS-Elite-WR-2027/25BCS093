import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/quiz_data.dart';
import '../../models/quiz_result.dart';
import '../../state/app_state.dart';
import '../../widgets/section_title.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, int> _answers = {};
  bool _submitted = false;

  int get _score {
    int score = 0;
    for (final q in QuizData.questions) {
      if (_answers[q.id] == q.correctIndex) score++;
    }
    return score;
  }

  Future<void> _submit() async {
    if (_answers.length < QuizData.questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions before submitting.')),
      );
      return;
    }
    setState(() => _submitted = true);
    final result = QuizResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      topic: 'General Science',
      score: _score,
      total: QuizData.questions.length,
      takenAt: DateTime.now(),
    );
    await context.read<AppState>().addQuizResult(result);
    if (!mounted) return;
    final percent = (_score / QuizData.questions.length * 100).round();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quiz result'),
        content: Text('You scored $_score/${QuizData.questions.length} ($percent%).\n\n${_feedback(percent)}'),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  String _feedback(int percent) {
    if (percent == 100) return 'Excellent! You understood the experiments very well.';
    if (percent >= 70) return 'Great work! You have a good understanding. Review the explanations to improve more.';
    if (percent >= 50) return 'Good try! Review the experiments and try again to improve your score.';
    return 'Keep learning! Revisit the experiments and read the explanations, then try again.';
  }

  void _retake() {
    setState(() {
      _answers.clear();
      _submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = QuizData.questions;
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz & Learning')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(
            title: 'Test your learning',
            subtitle: 'Answer the questions and check your understanding.',
          ),
          if (_submitted)
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Score: $_score/${questions.length}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_feedback((_score / questions.length * 100).round())),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          ...questions.asMap().entries.map((entry) {
            final index = entry.key;
            final q = entry.value;
            final selected = _answers[q.id];
            final isCorrect = selected == q.correctIndex;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Q${index + 1}. ${q.question}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Topic: ${q.topic}', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    ...List.generate(q.options.length, (i) {
                      final option = q.options[i];
                      final chosen = selected == i;
                      Color? tileColor;
                      IconData? icon;
                      if (_submitted) {
                        if (i == q.correctIndex) {
                          tileColor = Colors.green.withValues(alpha: 0.12);
                          icon = Icons.check_circle;
                        } else if (chosen && !isCorrect) {
                          tileColor = Colors.red.withValues(alpha: 0.10);
                          icon = Icons.cancel;
                        }
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(10)),
                        child: RadioListTile<int>(
                          value: i,
                          groupValue: selected,
                          onChanged: _submitted ? null : (v) => setState(() => _answers[q.id] = v!),
                          title: Text(option),
                          secondary: icon == null ? null : Icon(icon, color: i == q.correctIndex ? Colors.green : Colors.red),
                          contentPadding: EdgeInsets.zero,
                        ),
                      );
                    }),
                    if (_submitted) ...[
                      const Divider(),
                      Text(
                        isCorrect ? 'Correct!' : 'Correct answer: ${q.options[q.correctIndex]}',
                        style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? Colors.green : Colors.red.shade700),
                      ),
                      const SizedBox(height: 4),
                      Text(q.explanation),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          if (!_submitted)
            FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.check), label: const Text('Submit quiz'))
          else
            OutlinedButton.icon(onPressed: _retake, icon: const Icon(Icons.refresh), label: const Text('Retake quiz')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
