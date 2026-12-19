import 'package:flutter/material.dart';

enum PlaceCategory {
  restaurant,
  cafe,
  market,
  mosque,
}

extension PlaceCategoryX on PlaceCategory {
  String get label {
    switch (this) {
      case PlaceCategory.restaurant:
        return 'Ресторан';
      case PlaceCategory.cafe:
        return 'Кафе';
      case PlaceCategory.market:
        return 'Магазин';
      case PlaceCategory.mosque:
        return 'Мечеть';
    }
  }

  /// Название во множественном числе: для карточек категорий и фильтров.
  String get pluralLabel {
    switch (this) {
      case PlaceCategory.restaurant:
        return 'Рестораны';
      case PlaceCategory.cafe:
        return 'Кафе';
      case PlaceCategory.market:
        return 'Магазины';
      case PlaceCategory.mosque:
        return 'Мечети';
    }
  }

  IconData get icon {
    switch (this) {
      case PlaceCategory.restaurant:
        return Icons.restaurant;
      case PlaceCategory.cafe:
        return Icons.local_cafe;
      case PlaceCategory.market:
        return Icons.shopping_basket;
      case PlaceCategory.mosque:
        return Icons.mosque;
    }
  }

  Color get color {
    switch (this) {
      case PlaceCategory.restaurant:
        return Colors.red;
      case PlaceCategory.cafe:
        return Colors.brown;
      case PlaceCategory.market:
        return Colors.orange;
      case PlaceCategory.mosque:
        return Colors.green;
    }
  }
}