import 'package:flutter/material.dart';

class StoryCard extends StatelessWidget {
  final String storyText;
  const StoryCard({super.key, required this.storyText});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          // Star decorations
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("⭐", style: TextStyle(fontSize: 16)),
              SizedBox(width: 8),
              Text(
                "Today's Story",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
              SizedBox(width: 8),
              Text("⭐", style: TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),

          // Story text
          Text(
            storyText,
            style: const TextStyle(
              fontSize: 17,
              height: 1.6,
              color: Color(0xFF333333),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}