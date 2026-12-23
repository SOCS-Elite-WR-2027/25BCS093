import 'package:flutter/foundation.dart';
import '../data/experiment_data.dart';
import '../models/experiment.dart';
import '../models/notebook_entry.dart';
import '../models/quiz_result.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;
  bool _loaded = false;
  final Set<String> _completedExperimentIds = {};
  final List<NotebookEntry> _notebookEntries = [];
  final List<QuizResult> _quizResults = [];
  final Map<String, dynamic> _flags = {};

  bool get isLoaded => _loaded;
  List<NotebookEntry> get notebookEntries => List.unmodifiable(_notebookEntries);
  List<QuizResult> get quizResults => List.unmodifiable(_quizResults);
  Map<String, dynamic> get flags => Map.unmodifiable(_flags);

  List<Experiment> get experiments {
    return ExperimentData.experiments.map((e) {
      final done = _completedExperimentIds.contains(e.id);
      final started = _flags['started_${e.id}'] == true;
      return e.copyWith(
        status: done
            ? ExperimentStatus.completed
            : (started ? ExperimentStatus.inProgress : ExperimentStatus.notStarted),
      );
    }).toList();
  }

  int get completedExperimentsCount => _completedExperimentIds.length;
  int get totalExperimentsCount => ExperimentData.experiments.length;
  double get progressPercent =>
      totalExperimentsCount == 0 ? 0 : completedExperimentsCount / totalExperimentsCount;

  QuizResult? get latestQuizResult => _quizResults.isEmpty ? null : _quizResults.last;

  Future<void> load() async {
    final data = await _storage.loadState();
    if (data != null) {
      _completedExperimentIds
        ..clear()
        ..addAll(((data['completedExperimentIds'] as List<dynamic>?) ?? []).map((e) => e.toString()));
      _notebookEntries
        ..clear()
        ..addAll(((data['notebookEntries'] as List<dynamic>?) ?? [])
            .whereType<Map>()
            .map((e) => NotebookEntry.fromJson(Map<String, dynamic>.from(e))));
      _quizResults
        ..clear()
        ..addAll(((data['quizResults'] as List<dynamic>?) ?? [])
            .whereType<Map>()
            .map((e) => QuizResult.fromJson(Map<String, dynamic>.from(e))));
      _flags
        ..clear()
        ..addAll(Map<String, dynamic>.from((data['flags'] as Map?) ?? {}));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await _storage.saveState({
      'completedExperimentIds': _completedExperimentIds.toList(),
      'notebookEntries': _notebookEntries.map((e) => e.toJson()).toList(),
      'quizResults': _quizResults.map((e) => e.toJson()).toList(),
      'flags': _flags,
    });
  }

  Future<void> markExperimentStarted(String id) async {
    _flags['started_$id'] = true;
    await _save();
    notifyListeners();
  }

  Future<void> markExperimentCompleted(String id) async {
    _completedExperimentIds.add(id);
    _flags['started_$id'] = true;
    await _save();
    notifyListeners();
  }

  Future<void> setFlag(String key, dynamic value) async {
    _flags[key] = value;
    await _save();
    notifyListeners();
  }

  T? getFlag<T>(String key) {
    final v = _flags[key];
    if (v is T) return v;
    return null;
  }

  Future<void> addNotebookEntry(NotebookEntry entry) async {
    _notebookEntries.insert(0, entry);
    await _save();
    notifyListeners();
  }

  Future<void> updateNotebookEntry(NotebookEntry entry) async {
    final index = _notebookEntries.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    _notebookEntries[index] = entry;
    await _save();
    notifyListeners();
  }

  Future<void> deleteNotebookEntry(String id) async {
    _notebookEntries.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> addQuizResult(QuizResult result) async {
    _quizResults.add(result);
    await _save();
    notifyListeners();
  }
}
