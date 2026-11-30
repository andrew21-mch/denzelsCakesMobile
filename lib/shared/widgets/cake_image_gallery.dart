import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Swipeable cake photos that always show the whole cake.
///
/// Each photo is drawn with [BoxFit.contain] so nothing is cropped; the empty
/// space around it is filled with a blurred, darkened copy of the same photo
/// instead of flat bars. Tapping a photo opens [CakePhotoViewer] (full screen,
/// pinch to zoom).
class CakeImageGallery extends StatelessWidget {
  const CakeImageGallery({
    super.key,
    required this.images,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    this.heroTagPrefix = 'cake-photo',
  });

  final List<String> images;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: Center(
          child: Icon(
            Icons.cake_outlined,
            size: 96,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: controller,
          itemCount: images.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => CakePhotoViewer.open(
                context,
                images: images,
                initialIndex: index,
                heroTagPrefix: heroTagPrefix,
                onIndexChanged: (i) {
                  if (controller.hasClients) controller.jumpToPage(i);
                },
              ),
              child: _ContainedPhoto(
                url: images[index],
                heroTag: '$heroTagPrefix-$index',
              ),
            );
          },
        ),
        if (images.length > 1) ...[
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: _Dots(count: images.length, index: currentIndex),
          ),
          Positioned(
            right: 12,
            bottom: 8,
            child: _CounterPill(
              text: '${currentIndex + 1} / ${images.length}',
            ),
          ),
        ],
        Positioned(
          left: 12,
          bottom: 8,
          child: IgnorePointer(
            child: _CounterPill(
              icon: Icons.zoom_out_map,
              text: images.length > 1 ? 'Tap to view' : 'Tap to zoom',
            ),
          ),
        ),
      ],
    );
  }
}

class _ContainedPhoto extends StatelessWidget {
  const _ContainedPhoto({required this.url, required this.heroTag});

  final String url;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred backdrop so the contained photo never sits on empty bars.
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
            ),
          ),
        ),
        const ColoredBox(color: Color(0x59000000)),
        Hero(
          tag: heroTag,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            },
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image_outlined, size: 72, color: Colors.white70),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (count > 10) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? Colors.white : Colors.white54,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of small thumbnails under the gallery; tapping one jumps to it.
class CakeThumbnailStrip extends StatelessWidget {
  const CakeThumbnailStrip({
    super.key,
    required this.images,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = index == currentIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ColoredBox(
                  color: scheme.surfaceContainerHigh,
                  child: Image.network(
                    images[index],
                    // Thumbnails also show the whole photo.
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Full-screen photo viewer with swipe between photos and pinch to zoom.
class CakePhotoViewer extends StatefulWidget {
  const CakePhotoViewer({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.heroTagPrefix,
    this.onIndexChanged,
  });

  final List<String> images;
  final int initialIndex;
  final String heroTagPrefix;
  final ValueChanged<int>? onIndexChanged;

  static Future<void> open(
    BuildContext context, {
    required List<String> images,
    int initialIndex = 0,
    String heroTagPrefix = 'cake-photo',
    ValueChanged<int>? onIndexChanged,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, __, ___) => CakePhotoViewer(
          images: images,
          initialIndex: initialIndex,
          heroTagPrefix: heroTagPrefix,
          onIndexChanged: onIndexChanged,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<CakePhotoViewer> createState() => _CakePhotoViewerState();
}

class _CakePhotoViewerState extends State<CakePhotoViewer> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  final Map<int, TransformationController> _zoom = {};
  bool _zoomed = false;

  TransformationController _zoomFor(int index) =>
      _zoom.putIfAbsent(index, TransformationController.new);

  @override
  void dispose() {
    _controller.dispose();
    for (final c in _zoom.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            // Don't swipe pages while a photo is zoomed in; pan it instead.
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            onPageChanged: (i) {
              _zoomFor(_index).value = Matrix4.identity();
              setState(() {
                _index = i;
                _zoomed = false;
              });
              widget.onIndexChanged?.call(i);
            },
            itemBuilder: (context, index) {
              final zoom = _zoomFor(index);
              return GestureDetector(
                onDoubleTap: () {
                  final zoomedIn = zoom.value.getMaxScaleOnAxis() > 1.01;
                  zoom.value = zoomedIn
                      ? Matrix4.identity()
                      : (Matrix4.identity()..scaleByDouble(2.5, 2.5, 1, 1));
                  setState(() => _zoomed = !zoomedIn);
                },
                child: InteractiveViewer(
                  transformationController: zoom,
                  minScale: 1,
                  maxScale: 5,
                  onInteractionEnd: (_) {
                    final zoomed = zoom.value.getMaxScaleOnAxis() > 1.01;
                    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                  },
                  child: Center(
                    child: Hero(
                      tag: '${widget.heroTagPrefix}-$index',
                      child: Image.network(
                        widget.images[index],
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          );
                        },
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_outlined,
                          size: 72,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  if (widget.images.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        '${_index + 1} / ${widget.images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
