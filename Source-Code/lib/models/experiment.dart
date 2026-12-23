enum ExperimentStatus { notStarted, inProgress, completed }

class Experiment {
  final String id;
  final String title;
  final String category;
  final String description;
  final String route;
  final String icon;
  final ExperimentStatus status;

  const Experiment({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.route,
    required this.icon,
    this.status = ExperimentStatus.notStarted,
  });

  Experiment copyWith({ExperimentStatus? status}) {
    return Experiment(
      id: id,
      title: title,
      category: category,
      description: description,
      route: route,
      icon: icon,
      status: status ?? this.status,
    );
  }
}
