import 'package:flutter/material.dart';

class AvailabilityStatus extends StatelessWidget {
  final bool isAvailable;

  const AvailabilityStatus({
    super.key,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        isAvailable ? Colors.green.shade600 : Colors.red.shade600;

    return Text(
      isAvailable ? 'Available' : 'Unavailable',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: statusColor,
      ),
    );
  }
}