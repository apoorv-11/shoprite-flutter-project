import 'package:flutter/material.dart';

class AnalyticsStatCard extends StatelessWidget {

  final String title;
  final String value;

  const AnalyticsStatCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),

          const SizedBox(height: 8),

          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .headlineSmall,
          ),
        ],
      ),
    );
  }
}