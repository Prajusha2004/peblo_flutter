import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

enum AudioState { idle, loading, playing, done, error }
enum QuizState { hidden, visible, wrong, correct }

class StoryProvider extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  AudioState audioState = AudioState.idle;
  QuizState quizState = QuizState.hidden;
  String? selectedAnswer;
  bool buddyHappy = false;
  bool _hasStarted = false; // NEW: tracks if user tapped button

  final String storyText =
      "Once upon a time, a clever little robot named Pip "
      "lost his shiny blue gear in the Whispering Woods...";

  final QuizQuestion quiz = QuizQuestion.fromJson({
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  });

  StoryProvider() {
    _initTts();
  }

  void _initTts() async {
    await _tts.setLanguage("en-IN");
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.1);
    await _tts.setVolume(1.0);

    _tts.setCompletionHandler(() {
      // Only show quiz if user actually started the story
      if (_hasStarted) {
        audioState = AudioState.done;
        quizState = QuizState.visible;
        notifyListeners();
      }
    });

    _tts.setErrorHandler((message) {
      audioState = AudioState.error;
      notifyListeners();
    });
  }

  Future<void> playStory() async {
    try {
      _hasStarted = true; // Mark that user tapped button
      audioState = AudioState.loading;
      quizState = QuizState.hidden;
      selectedAnswer = null;
      buddyHappy = false;
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 800));
      audioState = AudioState.playing;
      notifyListeners();

      await _tts.speak(storyText);
    } catch (e) {
      audioState = AudioState.error;
      notifyListeners();
    }
  }

  void selectAnswer(String answer) {
    if (quizState == QuizState.correct) return;

    selectedAnswer = answer;

    if (answer == quiz.answer) {
      quizState = QuizState.correct;
      buddyHappy = true;
    } else {
      quizState = QuizState.wrong;
      Future.delayed(const Duration(milliseconds: 600), () {
        quizState = QuizState.visible;
        selectedAnswer = null; // Reset selection after wrong answer
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void retry() {
    _hasStarted = false;
    audioState = AudioState.idle;
    quizState = QuizState.hidden;
    selectedAnswer = null;
    buddyHappy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}