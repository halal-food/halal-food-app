import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/place.dart';

Marker buildPlaceMarker(
  BuildContext context,
  Place place,
  VoidCallback onTap,
) {
  return Marker(
    point: LatLng(
      place.latitude,
      place.longitude,
    ),
    width: 44,
    height: 44,
    child: GestureDetector(
      onTap: onTap,
      child: Icon(
        place.category == 'Mosque'
            ? Icons.mosque
            : Icons.restaurant,
        color: place.category == 'Mosque'
            ? Colors.green
            : Colors.red,
        size: 34,
      ),
    ),
  );
}
