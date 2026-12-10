import 'package:flutter/material.dart';

import 'biz_able_theme.dart';

class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(BizAbleSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: BizAbleSpacing.unit * 2),
          Icon(icon, size: 32, color: BizAbleColors.teal),
          const SizedBox(height: BizAbleSpacing.unit * 2),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: BizAbleSpacing.unit),
          Text(
            'This area is part of the BizAble demo. Its screen will be added '
            'in the next development slices.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
