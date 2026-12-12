import 'package:flutter/material.dart';

import 'motion_widgets.dart';

/// Gambar jaringan dengan shimmer hangat saat memuat, transisi fade-in halus,
/// dan pengganti saat gagal agar tata letak tetap rapi.
class MealImage extends StatelessWidget {
  const MealImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const _ImagePlaceholder(icon: Icons.restaurant);
    }
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (frame == null) const ShimmerBox(),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          const _ImagePlaceholder(icon: Icons.broken_image_outlined),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.secondaryContainer,
      child: Icon(icon, size: 40, color: colors.onSecondaryContainer),
    );
  }
}
