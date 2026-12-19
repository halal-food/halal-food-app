import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/theme/app_colors.dart';
import '../features/favorites/favorites_provider.dart';
import '../features/places/places_provider.dart';
import '../features/map/models/place.dart';
import '../features/map/models/place_category.dart';
import '../features/map/presentation/widgets/place_bottom_sheet.dart';
import '../widgets/common/load_error_view.dart';
import '../widgets/common/place_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final provider = context.watch<PlacesProvider>();

    // Берём только те id, для которых место ещё существует.
    final places = favorites.ids
        .map(provider.getById)
        .whereType<Place>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранное'),
      ),
      body: provider.isLoading && provider.places.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.hasError && provider.places.isEmpty && !favorites.isEmpty
          ? LoadErrorView(
        message: provider.errorMessage,
        onRetry: provider.load,
      )
          : places.isEmpty
          ? const _EmptyState()
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: places.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final place = places[index];

          return _FavoriteCard(
            place: place,
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => PlaceBottomSheet(place: place),
              );
            },
            onRemove: () => favorites.toggle(place.id),
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.place,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PlaceImage(
                  source: place.image,
                  width: 72,
                  height: 72,
                  iconSize: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (place.verified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: AppColors.success,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          place.category.icon,
                          size: 14,
                          color: place.category.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          place.category.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: place.category.color,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          '${place.rating}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Убрать из избранного',
                onPressed: onRemove,
                icon: const Icon(Icons.favorite, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'Пока пусто',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Откройте карточку места на карте и нажмите «В избранное».',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}