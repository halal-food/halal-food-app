import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Картинка места: из assets (assets/...) или из сети (https://...).
class PlaceImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;

  const PlaceImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 40,
  });

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
          : Icon(
        Icons.image_not_supported,
        size: iconSize,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _placeholder();

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: source,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => _placeholder(loading: true),
        errorWidget: (_, url, error) {
          debugPrint('PlaceImage: не загрузилась ссылка $url ($error)');
          return _placeholder();
        },
      );
    }

    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, error, __) {
        debugPrint('PlaceImage: нет файла в assets: $source ($error)');
        return _placeholder();
      },
    );
  }
}