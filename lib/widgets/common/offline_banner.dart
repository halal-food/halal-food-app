import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Полоска-предупреждение: показаны сохранённые данные, сервер недоступен.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, size: 18, color: AppColors.textPrimary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Нет связи с сервером. Показаны сохранённые данные.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}