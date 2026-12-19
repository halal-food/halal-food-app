import 'package:flutter/foundation.dart';

/// Номера вкладок нижней навигации.
class AppTab {
  AppTab._();

  static const int home = 0;
  static const int map = 1;
  static const int search = 2;
  static const int favorites = 3;
  static const int settings = 4;
}

/// Текущая вкладка. Позволяет переключаться между вкладками из любого экрана.
class NavigationProvider extends ChangeNotifier {
  int _index = AppTab.home;

  int get index => _index;

  void goTo(int index) {
    if (index == _index) return;
    _index = index;
    notifyListeners();
  }
}