import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/property.dart';
import '../../providers/house_provider.dart';
import '../theme/app_theme.dart';
import 'property_image.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    this.showCompare = false,
  });
  final Property property;
  final VoidCallback onTap;
  final bool showCompare;

  String get _price => NumberFormat.currency(
    locale: 'es_PE',
    symbol: 'S/ ',
    decimalDigits: 0,
  ).format(property.price);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final favorite = provider.isFavorite(property);
    return Semantics(
      button: true,
      label: '${property.title}, $_price, ${property.district}',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Hero(
                      tag: 'property-${property.id}',
                      child: SizedBox(
                        height: 204,
                        width: double.infinity,
                        child: PropertyImage(path: property.imagePath),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: _badge(property.operation),
                    ),
                    if (property.isDemo)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: _badge('DEMOSTRACIÓN', compact: true),
                      ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: _roundAction(
                        icon: favorite ? Icons.favorite : Icons.favorite_border,
                        color: favorite ? AppColors.danger : AppColors.ink,
                        label: favorite
                            ? 'Quitar de favoritos'
                            : 'Añadir a favoritos',
                        onTap: () => provider.toggleFavorite(property),
                        active: favorite,
                      ),
                    ),
                    if (showCompare)
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: _roundAction(
                          icon:
                              provider.comparison.any(
                                (p) => p.id == property.id,
                              )
                              ? Icons.check
                              : Icons.compare_arrows,
                          label: 'Comparar',
                          onTap: () {
                            provider.toggleComparison(property);
                            if (provider.comparison.length == 4) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Llegaste al máximo de 4 inmuebles.',
                                  ),
                                ),
                              );
                            }
                          },
                          active: provider.comparison.any(
                            (p) => p.id == property.id,
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              _price,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColors.forest,
                              ),
                            ),
                          ),
                          if (property.operation == 'Alquiler')
                            const Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: Text(
                                '/ mes',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        property.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${property.district}, Lima',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 13,
                        runSpacing: 6,
                        children: [
                          _meta(
                            Icons.bed_outlined,
                            '${property.bedrooms} dorm.',
                          ),
                          _meta(
                            Icons.bathtub_outlined,
                            '${property.bathrooms} baños',
                          ),
                          _meta(
                            Icons.square_foot,
                            '${property.totalArea.toStringAsFixed(0)} m²',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, {bool compact = false}) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 9 : 11,
      vertical: compact ? 6 : 8,
    ),
    decoration: BoxDecoration(
      color: compact
          ? AppColors.forest.withValues(alpha: .88)
          : Colors.white.withValues(alpha: .96),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: compact ? 9 : 11,
        letterSpacing: .3,
        fontWeight: FontWeight.w800,
        color: compact ? Colors.white : AppColors.forest,
      ),
    ),
  );

  Widget _roundAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.forest,
    bool active = false,
  }) => Semantics(
    label: label,
    button: true,
    child: Material(
      color: Colors.white.withValues(alpha: .96),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedScale(
          scale: active ? 1.08 : 1,
          duration: const Duration(milliseconds: 180),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      ),
    ),
  );

  Widget _meta(IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.muted),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
