import 'package:flutter/material.dart';

class VisibilityWarning extends StatelessWidget {
  final List<String> missingKeypoints;

  const VisibilityWarning({
    Key? key,
    required this.missingKeypoints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (missingKeypoints.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Missing: ${missingKeypoints.join(', ')}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
