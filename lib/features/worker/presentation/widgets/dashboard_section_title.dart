import 'package:flutter/material.dart';

class DashboardSectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const DashboardSectionTitle({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),

        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text("See All")),
      ],
    );
  }
}
