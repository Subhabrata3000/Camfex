import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';
import 'shimmer_loading.dart';

/// Cached network image with shimmer loading placeholder and graceful fallback.
/// Uses disk + memory cache to prevent stutter and OOM on scroll-heavy lists.
class NetworkImageWithFallback extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width, height;
  const NetworkImageWithFallback({super.key, required this.url, this.fit = BoxFit.cover, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _fallback();
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, __) => ShimmerLoading(
        height: height ?? 120,
        width: width ?? double.infinity,
        borderRadius: 0,
      ),
      errorWidget: (_, __, ___) => _fallback(),
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 100),
    );
  }

  Widget _fallback() => Container(
    width: width,
    height: height,
    color: AppColors.surfaceLight,
    child: const Icon(Icons.image_not_supported_outlined, color: AppColors.grey, size: 32),
  );
}
