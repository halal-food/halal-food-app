import 'package:flutter/material.dart';

/// Небольшая цветная «таблетка» с иконкой и текстом.
class InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double iconSize;

  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.iconSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}