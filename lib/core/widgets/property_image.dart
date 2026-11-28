import 'dart:io';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PropertyImage extends StatelessWidget {
  const PropertyImage({super.key, required this.path, this.fit = BoxFit.cover});
  final String? path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (path == null || path!.isEmpty) return _fallback();
    final image = path!.startsWith('http')
        ? Image.network(
            path!,
            fit: fit,
            semanticLabel: 'Fotografía de la propiedad',
            frameBuilder: _frameBuilder,
            errorBuilder: (_, __, ___) => _fallback(),
          )
        : Image.file(
            File(path!),
            fit: fit,
            semanticLabel: 'Fotografía de la propiedad',
            frameBuilder: _frameBuilder,
            errorBuilder: (_, __, ___) => _fallback(),
          );
    return image;
  }

  Widget _frameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (wasSynchronouslyLoaded || frame != null) {
      return AnimatedOpacity(
        opacity: 1,
        duration: const Duration(milliseconds: 220),
        child: child,
      );
    }
    return _fallback();
  }

  Widget _fallback() => Container(
    color: AppColors.sage,
    alignment: Alignment.center,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.home_work_outlined, size: 42, color: AppColors.leaf),
        SizedBox(height: 8),
        Text(
          'Vista previa no disponible',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.leaf, fontSize: 12),
        ),
      ],
    ),
  );
}
