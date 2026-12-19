import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../features/map/models/place.dart';
import '../../features/map/models/place_details.dart';
import 'info_pill.dart';

extension HalalTrustX on HalalTrust {
  String get label {
    switch (this) {
      case HalalTrust.certified:
        return 'Халяль-сертификат';
      case HalalTrust.teamVerified:
        return 'Проверено';
      case HalalTrust.unverified:
        return 'Не проверено';
    }
  }

  IconData get icon {
    switch (this) {
      case HalalTrust.certified:
        return Icons.workspace_premium;
      case HalalTrust.teamVerified:
        return Icons.verified;
      case HalalTrust.unverified:
        return Icons.help_outline;
    }
  }

  Color get color {
    switch (this) {
      case HalalTrust.certified:
        return AppColors.success;
      case HalalTrust.teamVerified:
        return Colors.teal;
      case HalalTrust.unverified:
        return Colors.grey;
    }
  }
}

/// Значок уровня доверия: сертификат, проверено командой или не проверено.
/// [compact] показывает только иконку с подсказкой (для карточек в списках).
class TrustBadge extends StatelessWidget {
  final Place place;
  final bool compact;
  final double size;

  const TrustBadge({
    super.key,
    required this.place,
    this.compact = false,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final trust = place.trustLevel;

    if (compact) {
      return Tooltip(
        message: trust.label,
        child: Icon(trust.icon, color: trust.color, size: size),
      );
    }

    return InfoPill(
      icon: trust.icon,
      label: trust.label,
      color: trust.color,
    );
  }
}