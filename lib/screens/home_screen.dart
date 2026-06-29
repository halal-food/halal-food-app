import 'package:flutter/material.dart';

import '../shared/data/categories.dart';
import '../shared/data/demo_places.dart';
import '../app/theme/app_spacing.dart';
import '../app/theme/app_text_styles.dart';
import '../widgets/home/category_card.dart';
import '../widgets/home/place_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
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

            ...demoPlaces.map(
                  (place) => PlaceCard(place: place),
            ),
          ],
        ),
      ),
    );
  }
}