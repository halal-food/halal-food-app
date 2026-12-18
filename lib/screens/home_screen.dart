import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/providers/user_location_provider.dart';
import '../features/map/data/places_repository.dart';
import '../features/map/presentation/widgets/place_bottom_sheet.dart';
import '../shared/data/categories.dart';
import '../app/theme/app_spacing.dart';
import '../app/theme/app_text_styles.dart';
import '../widgets/home/category_card.dart';
import '../widgets/home/place_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = context.watch<UserLocationProvider>();

    // Все места с расстоянием до пользователя (если позиция известна).
    final items = const PlacesRepository()
        .getAllPlaces()
        .map(
          (place) => (
      place: place,
      distance: location.distanceTo(place.latitude, place.longitude),
      ),
    )
        .toList();

    // Ближайшие места показываем первыми.
    if (location.position != null) {
      items.sort((a, b) => a.distance!.compareTo(b.distance!));
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Text(
              "📍 Москва",
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: AppSpacing.sm),

            const Text(
              "Halal Food",
              style: AppTextStyles.headline,
            ),

            const SizedBox(height: AppSpacing.sm),

            const Text(
              "Найдите проверенное халяльное место рядом",
              style: AppTextStyles.body,
            ),

            const SizedBox(height: AppSpacing.lg),

            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.search),
              label: const Text("Найти рядом"),
            ),

            const SizedBox(height: AppSpacing.xl),

            const Text(
              "Категории",
              style: AppTextStyles.title,
            ),

            const SizedBox(height: AppSpacing.md),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.2,
              ),
              itemBuilder: (context, index) {
                return CategoryCard(
                  category: categories[index],
                );
              },
            ),

            const SizedBox(height: AppSpacing.xl),

            const Text(
              "Проверенные рядом",
              style: AppTextStyles.title,
            ),

            const SizedBox(height: AppSpacing.md),

            ...items.map(
                  (item) => PlaceCard(
                place: item.place,
                distanceMeters: item.distance,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => PlaceBottomSheet(place: item.place),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}