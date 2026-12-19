import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/launcher_service.dart';
import '../../../../widgets/common/info_pill.dart';
import '../../../../widgets/common/place_image.dart';
import '../../../../widgets/common/trust_badge.dart';
import '../../../favorites/favorites_provider.dart';
import '../../models/place.dart';
import '../../models/place_category.dart';
import '../../models/place_details.dart';
import 'photo_viewer_screen.dart';

/// Полная страница заведения: фото, халяль-статус, контакты, отзывы.
class PlaceDetailScreen extends StatelessWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  static Future<void> open(BuildContext context, Place place) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlaceDetailScreen(place: place)),
    );
  }

  Future<void> _run(
      BuildContext context,
      Future<bool> action,
      String errorText,
      ) async {
    final ok = await action;
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFavorite = favorites.isFavorite(place.id);
    final launcher = LauncherService();

    void route() => _run(
      context,
      launcher.openRoute(
        latitude: place.latitude,
        longitude: place.longitude,
        name: place.name,
      ),
      'Не удалось открыть карты',
    );

    void call() => _run(
      context,
      launcher.call(place.phone),
      'Не удалось открыть набор номера',
    );

    void openSite() => _run(
      context,
      launcher.openWebsite(place.website),
      'Не удалось открыть сайт',
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: Colors.white,
            automaticallyImplyLeading: false,
            leading: _RoundIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Назад',
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              _RoundIconButton(
                icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
                tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
                onPressed: () => favorites.toggle(place.id),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _Gallery(images: place.gallery),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InfoPill(
                        icon: place.category.icon,
                        label: place.category.label,
                        color: place.category.color,
                      ),
                      InfoPill(
                        icon: place.isOpen
                            ? Icons.circle
                            : Icons.circle_outlined,
                        iconSize: 10,
                        label: place.isOpen ? 'Открыто' : 'Закрыто',
                        color: place.isOpen
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      TrustBadge(place: place),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 22),
                      const SizedBox(width: 6),
                      Text(
                        '${place.rating}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· отзывов: ${place.reviews}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: route,
                          icon: const Icon(Icons.directions),
                          label: const Text('Маршрут'),
                        ),
                      ),
                      if (place.phone.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: call,
                            icon: const Icon(Icons.phone),
                            label: const Text('Позвонить'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (place.address.isNotEmpty)
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: place.address,
                      onTap: route,
                    ),
                  if (place.workingHours.isNotEmpty)
                    _InfoRow(
                      icon: Icons.schedule,
                      text: place.workingHours,
                    ),
                  if (place.phone.isNotEmpty)
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      text: place.phone,
                      onTap: call,
                    ),
                  if (place.website.isNotEmpty)
                    _InfoRow(
                      icon: Icons.language,
                      text: place.website,
                      onTap: openSite,
                    ),
                  if (place.description.isNotEmpty)
                    _Section(
                      title: 'О заведении',
                      child: Text(
                        place.description,
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),
                    ),
                  _Section(
                    title: 'Халяль',
                    child: _HalalCard(place: place),
                  ),
                  if (place.services.isNotEmpty)
                    _Section(
                      title: 'Услуги',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: place.services
                            .map(
                              (service) => Chip(
                            label: Text(service),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppColors.primaryLight,
                            side: BorderSide.none,
                            labelStyle: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                            .toList(),
                      ),
                    ),
                  _Section(
                    title: 'Отзывы',
                    child: _ReviewsBlock(place: place),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String tooltip;
  final VoidCallback onPressed;

  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: CircleAvatar(
        backgroundColor: Colors.white,
        child: IconButton(
          padding: EdgeInsets.zero,
          iconSize: 22,
          tooltip: tooltip,
          icon: Icon(icon, color: color),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  final List<String> images;

  const _Gallery({required this.images});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;

    if (images.isEmpty) {
      return const PlaceImage(
        source: '',
        width: double.infinity,
        height: double.infinity,
        iconSize: 60,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) {
            return GestureDetector(
              onTap: () => PhotoViewerScreen.open(
                context,
                images: images,
                initialIndex: i,
              ),
              child: PlaceImage(
                source: images[i],
                width: double.infinity,
                height: double.infinity,
              ),
            );
          },
        ),
        if (images.length > 1)
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_index + 1} / ${images.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _InfoRow({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: onTap != null ? AppColors.primary : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HalalCard extends StatelessWidget {
  final Place place;

  const _HalalCard({required this.place});

  String get _headline {
    switch (place.trustLevel) {
      case HalalTrust.certified:
        return 'Есть действующий халяль-сертификат';
      case HalalTrust.teamVerified:
        return 'Проверено командой Halal Food';
      case HalalTrust.unverified:
        return 'Халяль-статус не подтверждён';
    }
  }

  @override
  Widget build(BuildContext context) {
    final trust = place.trustLevel;
    final color = trust.color;
    final cert = place.certificate;
    final verifiedLine = [
      if (place.verified)
        'Проверил: ${place.verifiedBy.isNotEmpty ? place.verifiedBy : 'команда Halal Food'}',
      if (place.verified && place.verifiedAt != null)
        formatDate(place.verifiedAt!),
    ].join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(trust.icon, color: color, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _headline,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (cert != null) ...[
            const SizedBox(height: 12),
            if (cert.issuer.isNotEmpty) _Line('Выдан: ${cert.issuer}'),
            if (cert.number.isNotEmpty) _Line('Номер: ${cert.number}'),
            if (cert.validUntil != null)
              cert.isExpired
                  ? _Line(
                'Срок действия истёк ${formatDate(cert.validUntil!)}',
                color: AppColors.error,
                bold: true,
              )
                  : _Line('Действует до ${formatDate(cert.validUntil!)}'),
            if (cert.image.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => PhotoViewerScreen.open(
                    context,
                    images: [cert.image],
                    title: 'Сертификат',
                  ),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Посмотреть сертификат'),
                ),
              ),
          ],
          if (verifiedLine.isNotEmpty) _Line(verifiedLine),
          if (trust == HalalTrust.unverified)
            const _Line(
              'Мы пока не подтверждали халяль-статус этого заведения. '
                  'Уточняйте у заведения перед посещением.',
            ),
          if (place.halalFacts.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final fact in place.halalFacts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(fact)),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 10),
          const Text(
            'Данные могут устаревать. При сомнениях уточняйте у заведения.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String text;
  final Color? color;
  final bool bold;

  const _Line(this.text, {this.color, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: color,
          fontWeight: bold ? FontWeight.bold : null,
        ),
      ),
    );
  }
}

class _ReviewsBlock extends StatelessWidget {
  final Place place;

  const _ReviewsBlock({required this.place});

  @override
  Widget build(BuildContext context) {
    final items = place.reviewItems;

    if (items.isEmpty) {
      return Text(
        place.reviews > 0
            ? 'Всего отзывов: ${place.reviews}'
            : 'Отзывов пока нет.',
        style: const TextStyle(color: AppColors.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final review in items) _ReviewTile(review: review),
        if (place.reviews > items.length)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Показаны последние ${items.length} из ${place.reviews}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final PlaceReview review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final initial =
    review.author.isNotEmpty ? review.author[0].toUpperCase() : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      review.author,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (review.date != null)
                      Text(
                        formatDate(review.date!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        i <= review.rating ? Icons.star : Icons.star_border,
                        size: 16,
                        color: Colors.amber,
                      ),
                  ],
                ),
                if (review.text.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(review.text, style: const TextStyle(height: 1.35)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}