import 'package:flutter/material.dart';

import '../../../../widgets/common/place_image.dart';

/// Полноэкранный просмотр фото с листанием и увеличением.
class PhotoViewerScreen extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final String title;

  const PhotoViewerScreen({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.title = '',
  });

  static Future<void> open(
      BuildContext context, {
        required List<String> images,
        int initialIndex = 0,
        String title = '',
      }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhotoViewerScreen(
          images: images,
          initialIndex: initialIndex,
          title: title,
        ),
      ),
    );
  }

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.images.length;
    final counter = count > 1 ? '${_index + 1} / $count' : '';
    final title = [widget.title, counter].where((t) => t.isNotEmpty).join('  ');

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: count,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) {
          return InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: SizedBox.expand(
              child: PlaceImage(
                source: widget.images[i],
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}