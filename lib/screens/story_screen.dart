import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/story_provider.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        if (provider.quizState == QuizState.correct) {
          _confettiController.play();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFFFF8F0),
          body: Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // Animated title
                      FadeInDown(
                        duration: const Duration(milliseconds: 600),
                        child: const Text(
                          "📖 Story Buddy",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      FadeInDown(
                        delay: const Duration(milliseconds: 200),
                        child: const Text(
                          "Your magical reading companion! ✨",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFAA99FF),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Buddy character
                      BuddyWidget(isHappy: provider.buddyHappy),
                      const SizedBox(height: 20),

                      // Story card
                      FadeInUp(
                        delay: const Duration(milliseconds: 300),
                        child: StoryCard(storyText: provider.storyText),
                      ),
                      const SizedBox(height: 24),

                      // Audio section
                      _buildAudioSection(provider),
                      const SizedBox(height: 24),

                      // Quiz
                      if (provider.quizState != QuizState.hidden)
                        QuizCard(
                          quiz: provider.quiz,
                          quizState: provider.quizState,
                          selectedAnswer: provider.selectedAnswer,
                          onAnswerSelected: provider.selectAnswer,
                        ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  colors: const [
                    Color(0xFF6C63FF),
                    Color(0xFFFF6584),
                    Color(0xFF43D98C),
                    Color(0xFFFFD166),
                  ],
                  numberOfParticles: 30,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAudioSection(StoryProvider provider) {
    switch (provider.audioState) {
      case AudioState.idle:
        return FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: _buildReadButton(provider),
        );

      case AudioState.loading:
        return Column(
          children: [
            const CircularProgressIndicator(
              color: Color(0xFF6C63FF),
            ),
            const SizedBox(height: 8),
            const Text(
              "Getting the story ready... ✨",
              style: TextStyle(
                color: Color(0xFF6C63FF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );

      case AudioState.playing:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.volume_up,
                  color: Color(0xFF6C63FF), size: 24),
              SizedBox(width: 8),
              Text(
                "Reading story...",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6C63FF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case AudioState.done:
        return FadeIn(
          child: const Text(
            "🌟 Great listening! Now answer the question!",
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF43D98C),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        );

      case AudioState.error:
        return Column(
          children: [
            const Text(
              "😔 Oops! Something went wrong.",
              style: TextStyle(color: Colors.red, fontSize: 15),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6584),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildReadButton(StoryProvider provider) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: provider.playStory,
          icon: const Icon(Icons.auto_stories, size: 24),
          label: const Text(
            "Read Me a Story!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 6,
            shadowColor:
                const Color(0xFF6C63FF).withOpacity(0.4),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Tap to hear the story! 👆",
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFFAAAAAA),
          ),
        ),
      ],
    );
  }
}