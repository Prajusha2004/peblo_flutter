import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import '../models/quiz_model.dart';
import '../providers/story_provider.dart';

class QuizCard extends StatefulWidget {
  final QuizQuestion quiz;
  final QuizState quizState;
  final String? selectedAnswer;
  final Function(String) onAnswerSelected;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.quizState,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(QuizCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger shake when wrong answer selected
    if (widget.quizState == QuizState.wrong &&
        oldWidget.quizState != QuizState.wrong) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: widget.quizState == QuizState.correct
          ? _buildSuccessState()
          : AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    widget.quizState == QuizState.wrong
                        ? 10 * (0.5 - _shakeAnimation.value).abs() * 6
                        : 0,
                    0,
                  ),
                  child: child,
                );
              },
              child: _buildQuizContent(),
            ),
    );
  }

  Widget _buildQuizContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: widget.quizState == QuizState.wrong
            ? Border.all(color: Colors.red, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          const Text(
            "🧠 Quiz Time!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6584),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.quiz.question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // Dynamically renders all options
          // Works for 3, 4, or 5 options automatically
          ...widget.quiz.options.map(
            (option) => _buildOptionButton(option),
          ),

          if (widget.quizState == QuizState.wrong)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                "Oops! Try again! 💪",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(String option) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            widget.onAnswerSelected(option);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.selectedAnswer == option
                ? const Color(0xFFFF6584)
                : const Color(0xFFF3F0FF),
            foregroundColor: widget.selectedAnswer == option
                ? Colors.white
                : const Color(0xFF6C63FF),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 2,
          ),
          child: Text(
            option,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessState() {
    return FadeIn(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF43D98C),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          children: [
            Text("🎉", style: TextStyle(fontSize: 48)),
            SizedBox(height: 8),
            Text(
              "Amazing! That's correct!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "You're so smart! ⭐",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}