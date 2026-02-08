import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../config/constants.dart';

class PriceComparisonTable extends StatelessWidget {
  final List<Map<String, dynamic>> pricesData;
  final Function(String supplierId)? onSupplierTap;

  const PriceComparisonTable({
    super.key,
    required this.pricesData,
    this.onSupplierTap,
  });

  @override
  Widget build(BuildContext context) {
    if (pricesData.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Aucun fournisseur pour ce produit',
            style: TextStyle(color: AppTheme.textLight),
          ),
        ),
      );
    }

    return Column(
      children: [
        // En-tête
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppTheme.primaryOrange,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Fournisseur',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Prix',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Distance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Lignes de données
        ...pricesData.asMap().entries.map((entry) {
          int index = entry.key;
          var data = entry.value;

          bool isLast = index == pricesData.length - 1;
          bool isCheapest = index == 0; // Déjà trié par prix

          return InkWell(
            onTap: onSupplierTap != null
                ? () => onSupplierTap!(data['supplier'].id)
                : null,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCheapest
                    ? AppTheme.successGreen.withOpacity(0.1)
                    : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.textLight.withOpacity(0.2),
                    width: isLast ? 0 : 1,
                  ),
                ),
                borderRadius: isLast
                    ? const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      )
                    : null,
              ),
              child: Row(
                children: [
                  // Fournisseur
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['supplier'].businessName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isCheapest
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: AppTheme.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (data['supplier'].verified)
                          const Row(
                            children: [
                              Icon(
                                Icons.verified,
                                size: 12,
                                color: AppTheme.successGreen,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Vérifié',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.successGreen,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),

                  // Prix
                  Expanded(
                    flex: 2,
                    child: Text(
                      AppConstants.formatPrice(data['price'].price),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isCheapest
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: isCheapest
                            ? AppTheme.successGreen
                            : AppTheme.primaryOrange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Distance
                  Expanded(
                    flex: 2,
                    child: Text(
                      data['distance'] != null
                          ? AppConstants.formatDistance(data['distance'])
                          : '-',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
