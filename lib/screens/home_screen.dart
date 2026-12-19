import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/theme/app_spacing.dart';
import '../app/theme/app_text_styles.dart';
import '../core/providers/navigation_provider.dart';
import '../core/providers/user_location_provider.dart';
import '../features/map/models/place_category.dart';
import '../features/map/presentation/widgets/place_bottom_sheet.dart';
import '../features/places/places_provider.dart';
import '../features/search/search_provider.dart';
import '../widgets/common/load_error_view.dart';
import '../widgets/common/offline_banner.dart';
import '../widgets/home/category_card.dart';
import '../widgets/home/place_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = context.watch<UserLocationProvider>();
    final placesState = context.watch<PlacesProvider>();
    final search = context.read<SearchProvider>();
    final navigation = context.read<NavigationProvider>();

    // Все места с расстоянием до пользователя (если позиция известна).
    final items = placesState.places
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
        child: RefreshIndicator(
          onRefresh: placesState.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                onPressed: () {
                  // Открываем поиск без фильтров: ближайшие места первыми.
                  search.reset();
                  navigation.goTo(AppTab.search);
                },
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
                itemCount: PlaceCategory.values.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  final category = PlaceCategory.values[index];

                  return CategoryCard(
                    category: category,
                    onTap: () {
                      search.openWithCategory(category);
                      navigation.goTo(AppTab.search);
                    },
                  );
                },
              ),

              const SizedBox(height: AppSpacing.xl),

              const Text(
                "Проверенные рядом",
                style: AppTextStyles.title,
              ),

              const SizedBox(height: AppSpacing.md),

              if (placesState.isOffline) const OfflineBanner(),

              if (placesState.isLoading && items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (placesState.hasError && items.isEmpty)
                LoadErrorView(
                  message: placesState.errorMessage,
                  onRetry: placesState.load,
                )
              else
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
      ),
    );
  }
}