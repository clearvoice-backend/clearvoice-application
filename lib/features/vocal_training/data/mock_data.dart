import '../domain/training_models.dart';

const mockTargetPhrase = 'Le chat dort sur le tapis';
const mockArticulationGuide = 'Position : Son "O" ouvert';

const mockTrainingWords = [
  TrainingWordModel(text: 'Le', status: 'good'),
  TrainingWordModel(text: 'chat', status: 'good'),
  TrainingWordModel(text: 'dort', status: 'bad'),
  TrainingWordModel(text: 'sur', status: 'good'),
  TrainingWordModel(text: 'le', status: 'good'),
  TrainingWordModel(text: 'tapis', status: 'bad'),
];

const mockTrainingExercises = [
  TrainingExerciseModel(title: 'Exercice de respiration', completed: true),
  TrainingExerciseModel(title: 'Voyelles prolongées', completed: true),
  TrainingExerciseModel(title: 'Consonnes difficiles', completed: false),
  TrainingExerciseModel(title: 'Phrases complexes', completed: false),
];
