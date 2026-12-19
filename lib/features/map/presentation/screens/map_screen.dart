import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../../core/controllers/map_controller.dart';
import '../../../../core/providers/user_location_provider.dart';

import '../../../places/places_provider.dart';
import '../widgets/place_bottom_sheet.dart';
import '../widgets/place_marker.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Москва: показываем сразу, пока GPS ещё не ответил.
  static const LatLng _defaultCenter = LatLng(55.7558, 37.6176);

  final AppMapController mapController = AppMapController();

  // null, пока позиция пользователя неизвестна.
  LatLng? userPosition;

  // Камеру можно двигать только после того, как карта построена.
  bool mapReady = false;

  // Идёт ручной поиск позиции (кнопка «моё местоположение»).
  bool locating = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<LatLng?> _fetchPosition() async {
    // Позицию определяет общий провайдер: главная берёт её оттуда же.
    return context.read<UserLocationProvider>().refresh();
  }

  /// Фоновая загрузка позиции при старте: карта уже на экране.
  Future<void> _loadLocation() async {
    final point = await _fetchPosition();
    if (!mounted || point == null) return;

    setState(() => userPosition = point);

    if (mapReady) {
      mapController.moveTo(point);
    }
  }

  Future<void> _goToCurrentLocation() async {
    if (locating) return;

    setState(() => locating = true);
    final point = await _fetchPosition();
    if (!mounted) return;

    setState(() {
      locating = false;
      if (point != null) userPosition = point;
    });

    if (point == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Не удалось определить местоположение. '
                'Проверьте GPS и разрешения приложения.',
          ),
        ),
      );
      return;
    }

    mapController.moveTo(point);
  }

  @override
  Widget build(BuildContext context) {
    final user = userPosition;
    final places = context.watch<PlacesProvider>().places;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCurrentLocation,
        child: locating
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : const Icon(Icons.my_location),
      ),
      body: FlutterMap(
        mapController: mapController.controller,
        options: MapOptions(
          initialCenter: user ?? _defaultCenter,
          initialZoom: 15,
          onMapReady: () {
            mapReady = true;

            // Позиция могла прийти раньше, чем построилась карта.
            final point = userPosition;
            if (point != null) {
              mapController.moveTo(point);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            // Перед релизом замените на настоящий applicationId приложения.
            userAgentPackageName: 'com.example.halal_food',
          ),
          MarkerLayer(
            markers: [
              if (user != null)
                Marker(
                  point: user,
                  width: 40,
                  height: 40,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              ...places.map(
                    (place) => buildPlaceMarker(
                  context,
                  place,
                      () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => PlaceBottomSheet(
                        place: place,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}