import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class BuddyWidget extends StatelessWidget {
  final bool isHappy;
  const BuddyWidget({super.key, required this.isHappy});

  @override
  Widget build(BuildContext context) {
    return Bounce(
      infinite: !isHappy,
      duration: const Duration(seconds: 2),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: isHappy
              ? const Color(0xFF43D98C)
              : const Color(0xFF6C63FF),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isHappy
                      ? const Color(0xFF43D98C)
                      : const Color(0xFF6C63FF))
                  .withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 4,
            )
          ],
        ),
        child: Center(
          child: Text(
            isHappy ? "🤖😄" : "🤖",
            style: const TextStyle(fontSize: 48),
          ),
        ),
      ),
    );
  }
}