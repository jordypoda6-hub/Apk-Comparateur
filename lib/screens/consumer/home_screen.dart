import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/suppliers_provider.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

/// Écran d'accueil consommateur
/// Barre de recherche + Catégories + Produits populaires
class ConsumerHomeScreen extends StatefulWidget {
  const ConsumerHomeScreen({super.key});

  @override
  State<ConsumerHomeScreen> createState() => _ConsumerHomeScreenState();
}

class _ConsumerHomeScreenState extends State<ConsumerHomeScreen> {
  String _selectedCategory = 'Tout';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    print('🏠 ConsumerHomeScreen initialisé');
    _loadData();
  }

  Future<void> _loadData() async {
    print('📊 Chargement des données...');

    setState(() {
      _isLoading = true;
    });

    try {
      final productsProvider = Provider.of<ProductsProvider>(
        context,
        listen: false,
      );
      final suppliersProvider = Provider.of<SuppliersProvider>(
        context,
        listen: false,
      );

      // Charger produits et fournisseurs en parallèle
      await Future.wait([
        productsProvider.loadAllProducts(),
        suppliersProvider.loadAllSuppliers(),
      ]);

      print('✅ Données chargées');
      print('   - ${productsProvider.allProducts.length} produits');
      print('   - ${suppliersProvider.allSuppliers.length} fournisseurs');
    } catch (e) {
      print('❌ Erreur chargement données: $e');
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

  void _onCategorySelected(String category) {
    print('🏷️ Catégorie sélectionnée: $category');
    setState(() {
      _selectedCategory = category;
    });
  }

  void _onSearchTap() {
    print('🔍 Navigation vers Search');
    Navigator.of(context).pushNamed('/consumer/search');
  }

  void _onProductTap(String productId) {
    print('📦 Produit sélectionné: $productId');
    Navigator.of(
      context,
    ).pushNamed('/consumer/product-detail',
        arguments: {'productId': productId});
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: _isLoading
            ? const LoadingWidget(message: 'Chargement...')
            : RefreshIndicator(
                onRefresh: _loadData,
                color: AppTheme.primaryColor,
                child: CustomScrollView(
                  slivers: [
                    // Header avec salutation
                    SliverToBoxAdapter(
                      child: _buildHeader(user?.name ?? 'Utilisateur'),
                    ),

                    // Barre de recherche
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SimpleSearchBar(
                          hintText: 'Rechercher un produit...',
                          onTap: _onSearchTap,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),

                    // Catégories
                    SliverToBoxAdapter(
                      child: CategoryChipList(
                        categories: AppCategories.all,
                        selectedCategory: _selectedCategory,
                        onCategorySelected: _onCategorySelected,
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),

                    // Section Produits
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Produits disponibles',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            TextButton(
                              onPressed: _onSearchTap,
                              child: const Text(
                                'Voir tout',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 12)),

                    // Liste des produits
                    _buildProductsList(),
                  ],
                ),
              ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader(String userName) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour 👋',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textDark.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              // Icône profil
              GestureDetector(
                onTap: () {
                  print('👤 Navigation vers Profile');
                  Navigator.of(context).pushNamed('/consumer/profile');
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppTheme.primaryColor,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    return Consumer<ProductsProvider>(
      builder: (context, productsProvider, child) {
        var products = productsProvider.allProducts;

        // Filtrer par catégorie
        if (_selectedCategory != 'Tout') {
          products =
              products.where((p) => p.category == _selectedCategory).toList();
          print(
            '🏷️ Filtré: ${products.length} produits dans $_selectedCategory',
          );
        }

        if (products.isEmpty) {
          return SliverFillRemaining(
            child: EmptyStates.noProducts(
              onAddProduct: _loadData,
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () => _onProductTap(product.id),
              );
            }, childCount: products.length),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textDark.withValues(alpha: 0.5),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 0,
        backgroundColor: Colors.transparent,
        onTap: (index) {
          print('📱 BottomNav item $index cliqué');
          switch (index) {
            case 0:
              // Déjà sur Home
              break;
            case 1:
              Navigator.of(context).pushNamed('/consumer/search');
              break;
            case 2:
              Navigator.of(context).pushNamed('/consumer/map');
              break;
            case 3:
              Navigator.of(context).pushNamed('/consumer/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            activeIcon: Icon(Icons.search),
            label: 'Rechercher',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
