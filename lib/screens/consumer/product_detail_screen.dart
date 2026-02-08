import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../widgets/category_chip.dart';
import '../../models/product_model.dart';
import '../../models/supplier_product_model.dart';
import '../../models/supplier_model.dart';
import '../../providers/products_provider.dart';
import '../../services/database_service.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/price_comparison_table.dart';

/// Écran détails d'un produit
/// Image + Infos + Comparaison prix fournisseurs
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isLoading = true;
  ProductModel? _product;
  List<SupplierProductModel> _supplierProducts = [];
  Map<String, SupplierModel> _suppliersMap = {};
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    print('📦 ProductDetailScreen initialisé (productId: ${widget.productId})');
    _loadProductDetails();
  }

  Future<void> _loadProductDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final productsProvider = Provider.of<ProductsProvider>(
        context,
        listen: false,
      );

      // Charger les détails du produit
      await productsProvider.loadProductById(widget.productId);

      // Récupérer le produit
      _product = productsProvider.allProducts.firstWhere(
        (p) => p.id == widget.productId,
        orElse: () => throw Exception('Produit non trouvé'),
      );

      print('✅ Produit chargé: ${_product!.name}');

      // Charger les prix des fournisseurs pour ce produit
      _supplierProducts = await productsProvider.getSupplierProductsByProductId(
        widget.productId,
      );

      print('✅ ${_supplierProducts.length} fournisseurs pour ce produit');

      // Charger les données complètes des fournisseurs
      print('📥 Chargement données fournisseurs...');
      _suppliersMap = {};
      for (var supplierProduct in _supplierProducts) {
        final supplier = await _db.getSupplier(supplierProduct.supplierId);
        if (supplier != null) {
          _suppliersMap[supplierProduct.supplierId] = supplier;
          print('✅ Fournisseur chargé: ${supplier.businessName}');
        } else {
          print('⚠️ Fournisseur introuvable: ${supplierProduct.supplierId}');
        }
      }

      print('✅ ${_suppliersMap.length} fournisseurs disponibles');
    } catch (e) {
      print('❌ Erreur chargement produit: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSupplierTap(String supplierId) {
    print('🏪 Fournisseur sélectionné: $supplierId');
    // TODO: Navigation vers détails fournisseur
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Détails fournisseur à venir')),
    );
  }

  void _onShowOnMap() {
    print('🗺️ Afficher sur la carte');
    Navigator.of(
      context,
    ).pushNamed('/consumer/map', arguments: {'productId': widget.productId});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: LoadingWidget(message: 'Chargement...'));
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: EmptyStates.noProducts(
          onAddProduct: _loadProductDetails,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // AppBar avec image
          _buildAppBar(),

          // Contenu
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Infos produit
                _buildProductInfo(),

                const SizedBox(height: 24),

                // Section comparaison prix
                _buildPriceComparisonSection(),

                const SizedBox(height: 100), // Espace pour bouton flottant
              ],
            ),
          ),
        ],
      ),

      // Bouton "Voir sur la carte"
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onShowOnMap,
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.map, color: Colors.white),
        label: const Text(
          'Voir sur la carte',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back, color: AppTheme.textDark),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: _product!.imageUrl.isNotEmpty
            ? Image.network(
                _product!.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('❌ Erreur chargement image: ${_product!.imageUrl}');
                  return _buildImagePlaceholder();
                },
              )
            : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          AppCategories.getIcon(_product!.category),
          size: 100,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Catégorie
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _product!.category,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Nom produit
          Text(
            _product!.name,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),

          // Unité
          Row(
            children: [
              Icon(
                Icons.scale_outlined,
                size: 18,
                color: AppTheme.textDark.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Text(
                'Vendu au ${_product!.unit}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textDark.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats
          Row(
            children: [
              _buildStatChip(
                Icons.store,
                '${_supplierProducts.length} fournisseurs',
              ),
              const SizedBox(width: 12),
              if (_supplierProducts.isNotEmpty)
                _buildStatChip(
                  Icons.local_offer,
                  'À partir de ${_getMinPrice()} FCFA',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceComparisonSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comparaison des prix',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 16),
          if (_supplierProducts.isEmpty)
            const EmptyStateWidget(
              icon: Icons.store_outlined,
              message: 'Aucun fournisseur',
              subtitle: 'Ce produit n\'est pas encore disponible',
            )
          else
            PriceComparisonTable(
              pricesData: _supplierProducts
                  .where((sp) => _suppliersMap.containsKey(sp.supplierId))
                  .map((sp) => {
                        'supplier': _suppliersMap[sp.supplierId],
                        'price': sp,
                        'stock': sp.stock,
                        'distance': null,
                      })
                  .toList(),
              onSupplierTap: _onSupplierTap,
            ),
        ],
      ),
    );
  }

  String _getMinPrice() {
    if (_supplierProducts.isEmpty) return '0';

    final prices = _supplierProducts.map((sp) => sp.price).toList();
    prices.sort();
    return AppConstants.formatPrice(prices.first);
  }
}
