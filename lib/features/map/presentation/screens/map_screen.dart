import '../widgets/place_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/controllers/map_controller.dart';
import '../../../../core/services/location_service.dart';

import '../../data/demo_places.dart';
import '../widgets/place_marker.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final AppMapController mapController = AppMapController();
  final LocationService locationService = LocationService();

  LatLng currentPosition = const LatLng(55.7558, 37.6176);
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      final position = await locationService.getCurrentLocation();
      if (position != null) {
        currentPosition = LatLng(position.latitude, position.longitude);
      }
    } catch (e) {
      debugPrint('GPS error: $e');
    }
    if (!mounted) return;
    setState(() => loading = false);
    mapController.moveTo(currentPosition);
  }

  Future<void> _goToCurrentLocation() async {
    final position = await locationService.getCurrentLocation();
    if (position == null) return;
    currentPosition = LatLng(position.latitude, position.longitude);
    mapController.moveTo(currentPosition);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCurrentLocation,
        child: const Icon(Icons.my_location),
      ),
      body: FlutterMap(
        mapController: mapController.controller,
        options: MapOptions(
          initialCenter: currentPosition,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.halal_food',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: currentPosition,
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
              ...demoPlaces.map(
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
