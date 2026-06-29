import '../models/place.dart';

const demoPlaces = [

  Place(
    id: '1',
    name: 'Halal Grill',
    category: 'Ресторан',
    city: 'Москва',
    address: 'ул. Тверская, 10',
    latitude: 55.7558,
    longitude: 37.6176,
    rating: 4.9,
    verified: true,
    openNow: true,
    distanceKm: 0.4,
  ),

  Place(
    id: '2',
    name: 'Istanbul Cafe',
    category: 'Кафе',
    city: 'Москва',
    address: 'Арбат, 15',
    latitude: 55.7520,
    longitude: 37.6040,
    rating: 4.7,
    verified: true,
    openNow: true,
    distanceKm: 1.2,
  ),

  Place(
    id: '3',
    name: 'Dagestan Food',
    category: 'Шаурма',
    city: 'Москва',
    address: 'Ленинский проспект, 25',
    latitude: 55.7050,
    longitude: 37.5820,
    rating: 4.8,
    verified: false,
    openNow: false,
    distanceKm: 2.4,
  ),

];