import 'package:flutter/material.dart';

import 'product_parts.dart';

/// Photos on the whole screen: swipe, and pinch to zoom.
Future<void> showProductPhotos(
  BuildContext context,
  List<String> photos,
  int first, {
  void Function(String url)? onSave,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _Viewer(photos, first, onSave),
  ),
);

class _Viewer extends StatefulWidget {
  const _Viewer(this.photos, this.first, this.onSave);

  final List<String> photos;
  final int first;

  /// Null when they are not for keeping.
  final void Function(String url)? onSave;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final _pages = PageController(initialPage: widget.first);
  late int _index = widget.first;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text(
        '${_index + 1} / ${widget.photos.length}',
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      actions: [
        if (widget.onSave != null)
          IconButton(
            tooltip: 'Save photo',
            onPressed: () => widget.onSave!(widget.photos[_index]),
            icon: const Icon(Icons.download_rounded),
          ),
      ],
    ),
    body: PageView.builder(
      controller: _pages,
      itemCount: widget.photos.length,
      onPageChanged: (index) => setState(() => _index = index),
      itemBuilder: (context, index) => InteractiveViewer(
        maxScale: 5,
        child: SizedBox.expand(
          child: ProductPhoto(
            widget.photos[index],
            width: MediaQuery.sizeOf(context).width * 2,
            fit: BoxFit.contain,
          ),
        ),
      ),
    ),
  );
}
