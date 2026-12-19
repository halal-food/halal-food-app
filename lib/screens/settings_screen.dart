import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../app/app_info.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_spacing.dart';
import '../core/providers/user_location_provider.dart';
import '../features/favorites/favorites_provider.dart';

enum _LocationStatus { loading, granted, denied, deniedForever, serviceOff }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  _LocationStatus _status = _LocationStatus.loading;
  late final UserLocationProvider _location;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Позиция обновилась (например, с карты): значит, статус мог измениться.
    _location = context.read<UserLocationProvider>();
    _location.addListener(_refreshStatus);

    _refreshStatus();
  }

  @override
  void dispose() {
    _location.removeListener(_refreshStatus);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Вернулись из системных настроек: перечитываем статус.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      final permission = await Geolocator.checkPermission();

      final status = !enabled
          ? _LocationStatus.serviceOff
          : switch (permission) {
        LocationPermission.whileInUse ||
        LocationPermission.always =>
        _LocationStatus.granted,
        LocationPermission.deniedForever => _LocationStatus.deniedForever,
        _ => _LocationStatus.denied,
      };

      if (mounted && status != _status) {
        setState(() => _status = status);
      }
    } catch (e) {
      debugPrint('Location status error: $e');
    }
  }

  Future<void> _onLocationTap() async {
    switch (_status) {
      case _LocationStatus.loading:
        return;
      case _LocationStatus.serviceOff:
        await Geolocator.openLocationSettings();
      case _LocationStatus.deniedForever:
      case _LocationStatus.granted:
        await Geolocator.openAppSettings();
      case _LocationStatus.denied:
        final permission = await Geolocator.requestPermission();
        await _refreshStatus();

        final allowed = permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
        if (allowed && mounted) {
          // Сразу обновляем позицию: карта и главная подхватят её.
          _location.refresh();
        }
    }
  }

  Future<void> _confirmClearFavorites() async {
    final favorites = context.read<FavoritesProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить избранное?'),
        content: Text(
          'Будет удалено мест: ${favorites.ids.length}. '
              'Это действие нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await favorites.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Избранное очищено')),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: AppInfo.name,
      applicationVersion: AppInfo.version,
      applicationIcon: const Icon(
        Icons.restaurant_menu,
        size: 40,
        color: AppColors.primary,
      ),
      children: const [
        SizedBox(height: 12),
        Text(AppInfo.description),
        SizedBox(height: 12),
        Text('Карта: © участники OpenStreetMap.'),
      ],
    );
  }

  ({String subtitle, IconData icon, Color color}) get _locationView {
    switch (_status) {
      case _LocationStatus.loading:
        return (
        subtitle: 'Проверяем…',
        icon: Icons.location_searching,
        color: AppColors.textSecondary,
        );
      case _LocationStatus.granted:
        return (
        subtitle: 'Разрешён. Нажмите, чтобы изменить в настройках',
        icon: Icons.location_on,
        color: AppColors.success,
        );
      case _LocationStatus.denied:
        return (
        subtitle: 'Не разрешён. Нажмите, чтобы разрешить',
        icon: Icons.location_off,
        color: AppColors.warning,
        );
      case _LocationStatus.deniedForever:
        return (
        subtitle: 'Запрещён. Нажмите, чтобы открыть настройки приложения',
        icon: Icons.location_off,
        color: AppColors.error,
        );
      case _LocationStatus.serviceOff:
        return (
        subtitle: 'Геолокация выключена. Нажмите, чтобы включить',
        icon: Icons.location_disabled,
        color: AppColors.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesCount = context.watch<FavoritesProvider>().ids.length;
    final view = _locationView;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const _SectionTitle('Геолокация'),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(view.icon, color: view.color),
                title: const Text('Доступ к местоположению'),
                subtitle: Text(view.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: _onLocationTap,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Данные'),
          _SettingsCard(
            children: [
              ListTile(
                enabled: favoritesCount > 0,
                leading: const Icon(Icons.favorite_border),
                title: const Text('Очистить избранное'),
                subtitle: Text(
                  favoritesCount > 0
                      ? 'Сохранено мест: $favoritesCount'
                      : 'В избранном пока ничего нет',
                ),
                onTap: favoritesCount > 0 ? _confirmClearFavorites : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('О приложении'),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(AppInfo.name),
                subtitle: const Text('Версия ${AppInfo.version}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showAbout,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}