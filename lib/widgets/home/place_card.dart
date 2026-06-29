import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_text_styles.dart';
import '../../shared/models/place.dart';

class PlaceCard extends StatelessWidget {
  final Place place;

  const PlaceCard({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [

                Expanded(
                  child: Text(
                    place.name,
                    style: AppTextStyles.title,
                  ),
                ),

                if (place.verified)
                  const Icon(
                    Icons.verified,
                    color: AppColors.success,
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              place.category,
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              place.address,
              style: AppTextStyles.body,
            ),

            const SizedBox(height: AppSpacing.md),

            Row(
              children: [

                const Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 20,
                ),

                const SizedBox(width: 4),

                Text(
                  place.rating.toString(),
                  style: AppTextStyles.body,
                ),

                const Spacer(),

                Icon(
                  place.openNow
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: place.openNow
                      ? AppColors.success
                      : AppColors.error,
                ),

                const SizedBox(width: 6),

                Text(
                  place.openNow ? "Открыто" : "Закрыто",
                  style: AppTextStyles.caption,
                ),
              ],
            ),

            const Divider(),

            Row(
              children: [

                const Icon(Icons.location_on),

                const SizedBox(width: 6),

                Text(
                  "${place.distanceKm} км",
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}