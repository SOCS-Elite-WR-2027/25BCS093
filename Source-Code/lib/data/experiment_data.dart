import '../core/routes/app_routes.dart';
import '../models/experiment.dart';

class ExperimentData {
  static const List<Experiment> experiments = [
    Experiment(
      id: 'circuit',
      title: 'Electrical Circuit',
      category: 'Physics',
      description: 'Build a simple circuit and see how electricity lights a bulb.',
      route: AppRoutes.circuit,
      icon: 'bolt',
    ),
    Experiment(
      id: 'chemistry',
      title: 'Chemistry Reactions',
      category: 'Chemistry',
      description: 'Mix safe virtual materials and observe reactions.',
      route: AppRoutes.chemistry,
      icon: 'science',
    ),
    Experiment(
      id: 'plant',
      title: 'Plant Growth',
      category: 'Biology',
      description: 'Change water and sunlight to learn what plants need.',
      route: AppRoutes.plant,
      icon: 'eco',
    ),
  ];
}
