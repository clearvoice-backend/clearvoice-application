class TrainingWordModel {
  final String text;
  final String status;

  const TrainingWordModel({required this.text, required this.status});
}

class TrainingExerciseModel {
  final String title;
  final bool completed;

  const TrainingExerciseModel({required this.title, required this.completed});
}
