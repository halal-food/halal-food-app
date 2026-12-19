import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/providers/navigation_provider.dart';
import 'core/providers/user_location_provider.dart';
import 'features/favorites/favorites_provider.dart';
import 'features/places/places_provider.dart';
import 'features/search/search_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Загружаем сохранённое избранное до первого кадра.
  final favorites = FavoritesProvider();
  await favorites.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider(create: (_) => UserLocationProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => PlacesProvider()..load()),
      ],
      child: const HalalFoodApp(),
    ),
  );
}