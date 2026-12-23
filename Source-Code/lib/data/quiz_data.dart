import '../models/quiz_question.dart';

class QuizData {
  static const List<QuizQuestion> questions = [
    QuizQuestion(
      id: 'q1',
      topic: 'Electricity',
      question: 'What is needed for a bulb to light up in a simple circuit?',
      options: ['A broken wire', 'A complete circuit', 'Only a switch', 'Only a battery case'],
      correctIndex: 1,
      explanation: 'Electric current flows only when the circuit is complete.',
    ),
    QuizQuestion(
      id: 'q2',
      topic: 'Electricity',
      question: 'What does a switch do in a circuit?',
      options: ['Stores electricity', 'Opens or closes the circuit', 'Changes bulb color', 'Makes wires longer'],
      correctIndex: 1,
      explanation: 'A switch controls the flow of electricity by opening or closing the circuit.',
    ),
    QuizQuestion(
      id: 'q3',
      topic: 'Chemistry',
      question: 'Which is a sign that a chemical reaction may have happened?',
      options: ['A new color or gas appears', 'The cup becomes invisible', 'Numbers disappear', 'The table moves'],
      correctIndex: 0,
      explanation: 'Color change, gas bubbles, or a new substance can indicate a chemical reaction.',
    ),
    QuizQuestion(
      id: 'q4',
      topic: 'Chemistry',
      question: 'Why should we follow safety instructions during experiments?',
      options: ['To make experiments boring', 'To stay safe and avoid harm', 'To skip learning', 'To break equipment'],
      correctIndex: 1,
      explanation: 'Safety rules protect people and help experiments be done responsibly.',
    ),
    QuizQuestion(
      id: 'q5',
      topic: 'Plants',
      question: 'What do plants need to grow well?',
      options: ['Only darkness', 'Water and sunlight', 'Only sand', 'Plastic leaves'],
      correctIndex: 1,
      explanation: 'Plants need water, sunlight, air, and nutrients to grow healthy.',
    ),
    QuizQuestion(
      id: 'q6',
      topic: 'Plants',
      question: 'What may happen if a plant gets no water for a long time?',
      options: ['It may wilt', 'It turns into metal', 'It grows faster', 'It glows'],
      correctIndex: 0,
      explanation: 'Without water, plants lose firmness and can wilt or die.',
    ),
  ];
}
