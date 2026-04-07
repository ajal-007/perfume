import 'package:flutter/material.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  Widget box({double height = 20, double width = double.infinity}) {
    return Container(
      height: height,
      width: width,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🔹 Profile card skeleton
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        const SizedBox(height: 20),

        // 🔹 Quick actions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            3,
            (index) => Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                box(height: 10, width: 50),
              ],
            ),
          ),
        ),

        const SizedBox(height: 25),

        // 🔹 Sections
        box(height: 16, width: 100),

        const SizedBox(height: 10),

        // 🔹 List items
        ...List.generate(
          6,
          (index) => box(height: 50),
        ),
      ],
    );
  }
}