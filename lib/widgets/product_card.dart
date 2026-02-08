import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final double? lowestPrice;
  final int? suppliersCount;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.lowestPrice,
    this.suppliersCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppTheme.cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du produit
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: _buildImage(),
            ),

            // Informations
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom du produit
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Catégorie
                  Text(
                    product.category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLight,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Prix (si disponible)
                  if (lowestPrice != null) ...[
                    Row(
                      children: [
                        const Text(
                          'À partir de ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        Text(
                          AppConstants.formatPrice(lowestPrice!),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Nombre de fournisseurs
                    if (suppliersCount != null)
                      Text(
                        '$suppliersCount fournisseur${suppliersCount! > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textLight,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (product.imageUrl.isEmpty || product.imageUrl == 'placeholder') {
      return Container(
        height: 120,
        color: AppTheme.backgroundColor,
        child: const Center(
          child: Icon(
            Icons.shopping_basket,
            size: 48,
            color: AppTheme.textLight,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: product.imageUrl,
      height: 120,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        height: 120,
        color: AppTheme.backgroundColor,
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryOrange),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        height: 120,
        color: AppTheme.backgroundColor,
        child: const Center(
          child: Icon(Icons.broken_image, size: 48, color: AppTheme.textLight),
        ),
      ),
    );
  }
}
