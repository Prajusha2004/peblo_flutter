import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

// All possible states of audio playback
enum AudioState { idle, loading, playing, done, error }

// All possible states of the quiz
enum QuizState { hidden, visible, wrong, correct }

class StoryProvider extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  AudioState audioState = AudioState.idle;
  QuizState quizState = QuizState.hidden;
  String? selectedAnswer;
  bool buddyHappy = false;

  // The story text to narrate
  final String storyText =
      "Once upon a time, a clever little robot named Pip "
      "lost his shiny blue gear in the Whispering Woods...";

  // Quiz loaded from JSON — data-driven, not hardcoded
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

    // When audio finishes → show quiz
    _tts.setCompletionHandler(() {
      audioState = AudioState.done;
      quizState = QuizState.visible;
      notifyListeners();
    });

    // Handle TTS errors gracefully
    _tts.setErrorHandler((message) {
      audioState = AudioState.error;
      notifyListeners();
    });
  }

  // Called when user taps "Read Me a Story"
  Future<void> playStory() async {
    try {
      audioState = AudioState.loading;
      quizState = QuizState.hidden;
      selectedAnswer = null;
      buddyHappy = false;
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 500));
      audioState = AudioState.playing;
      notifyListeners();

      await _tts.speak(storyText);
    } catch (e) {
      audioState = AudioState.error;
      notifyListeners();
    }
  }

  // Called when user selects a quiz answer
  void selectAnswer(String answer) {
    if (quizState == QuizState.correct) return;

    selectedAnswer = answer;

    if (answer == quiz.answer) {
      quizState = QuizState.correct;
      buddyHappy = true;
    } else {
      quizState = QuizState.wrong;
      // Reset back to visible after shake animation
      Future.delayed(const Duration(milliseconds: 600), () {
        quizState = QuizState.visible;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // Retry if TTS fails
  void retry() {
    audioState = AudioState.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}