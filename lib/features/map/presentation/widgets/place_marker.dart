import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/place.dart';
import '../../models/place_category.dart';

Marker buildPlaceMarker(
    BuildContext context,
    Place place,
    VoidCallback onTap,
    ) {
  IconData icon;
  Color color;

  switch (place.category) {
    case PlaceCategory.restaurant:
      icon = Icons.restaurant;
      color = Colors.red;
      break;

    case PlaceCategory.cafe:
      icon = Icons.local_cafe;
      color = Colors.brown;
      break;

    case PlaceCategory.market:
      icon = Icons.shopping_basket;
      color = Colors.orange;
      break;

    case PlaceCategory.mosque:
      icon = Icons.mosque;
      color = Colors.green;
      break;
  }

  return Marker(
    point: LatLng(
      place.latitude,
      place.longitude,
    ),
    width: 46,
    height: 46,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: color,
          size: 28,
        ),
      ),
    ),
  );
}