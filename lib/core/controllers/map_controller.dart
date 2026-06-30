import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class AppMapController {
  final controller = MapController();

  void moveTo(LatLng point, {double zoom = 16}) {
    controller.move(point, zoom);
  }
}