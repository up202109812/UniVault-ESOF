import 'package:flutter/material.dart';

class CreditBadge extends StatelessWidget {
  final int credits;
  final double? size;
  final Color? backgroundColor;
  final Color? textColor;

  const CreditBadge({
    super.key,
    required this.credits,
    this.size,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final double badgeSize = size ?? 48.0;
    final Color bgColor = backgroundColor ?? const Color(0xFF1A1A2E);
    final Color txtColor = textColor ?? Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
          const SizedBox(width: 6),
          Text(
            '$credits',
            style: TextStyle(
              color: txtColor,
              fontWeight: FontWeight.bold,
              fontSize: badgeSize * 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
