import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_spacing.dart';
import '../core/providers/user_location_provider.dart';
import '../features/map/models/place_category.dart';
import '../features/map/presentation/widgets/place_bottom_sheet.dart';
import '../features/places/places_provider.dart';
import '../features/search/search_provider.dart';
import '../widgets/common/load_error_view.dart';
import '../widgets/common/offline_banner.dart';
import '../widgets/home/place_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  late final SearchProvider _search;

  @override
  void initState() {
    super.initState();
    _search = context.read<SearchProvider>();
    _controller.text = _search.query;
    // Запрос могут сбросить снаружи (например, кнопка на главной).
    _search.addListener(_syncText);
  }

  void _syncText() {
    if (_controller.text == _search.query) return;
    _controller.value = TextEditingValue(
      text: _search.query,
      selection: TextSelection.collapsed(offset: _search.query.length),
    );
  }

  @override
  void dispose() {
    _search.removeListener(_syncText);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final location = context.watch<UserLocationProvider>();
    final placesState = context.watch<PlacesProvider>();

    final items = search
        .apply(placesState.places)
        .map(
          (place) => (
      place: place,
      distance: location.distanceTo(place.latitude, place.longitude),
      ),
    )
        .toList();

    // Ближайшие первыми; без позиции: по рейтингу.
    if (location.position != null) {
      items.sort((a, b) => a.distance!.compareTo(b.distance!));
    } else {
      items.sort((a, b) => b.place.rating.compareTo(a.place.rating));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Поиск'),
        actions: [
          if (search.hasFilters)
            TextButton(
              onPressed: search.reset,
              child: const Text('Сбросить'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (placesState.isOffline)
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: OfflineBanner(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _controller,
              onChanged: search.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Название, адрес или услуга',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.query.isEmpty
                    ? null
                    : IconButton(
                  tooltip: 'Очистить',
                  icon: const Icon(Icons.close),
                  onPressed: () => search.setQuery(''),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                ChoiceChip(
                  label: const Text('Все'),
                  selected: search.category == null,
                  onSelected: (_) => search.setCategory(null),
                ),
                for (final category in PlaceCategory.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: Icon(category.icon, size: 18, color: category.color),
                    label: Text(category.pluralLabel),
                    selected: search.category == category,
                    onSelected: (_) => search.setCategory(
                      search.category == category ? null : category,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 4,
            ),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Открыто сейчас'),
                  selected: search.onlyOpen,
                  onSelected: (_) => search.toggleOnlyOpen(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Проверено'),
                  selected: search.onlyVerified,
                  onSelected: (_) => search.toggleOnlyVerified(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              4,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Найдено: ${items.length}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: placesState.isLoading && placesState.places.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : placesState.hasError && placesState.places.isEmpty
                ? LoadErrorView(
              message: placesState.errorMessage,
              onRetry: placesState.load,
            )
                : items.isEmpty
                ? const _NothingFound()
                : RefreshIndicator(
              onRefresh: placesState.refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return PlaceCard(
                    place: item.place,
                    distanceMeters: item.distance,
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => PlaceBottomSheet(place: item.place),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: AppColors.textSecondary),
            SizedBox(height: 16),
            Text(
              'Ничего не найдено',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Измените запрос или сбросьте фильтры.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}