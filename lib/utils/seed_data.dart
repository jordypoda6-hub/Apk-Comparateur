import 'package:cloud_firestore/cloud_firestore.dart';

/// Script pour remplir la base de données Firebase avec des données de test
class SeedData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Ajouter les fournisseurs et leurs produits
  static Future<void> seedSuppliers() async {
    print('🌱 Début du seed data pour fournisseurs...');

    try {
      // Liste des fournisseurs à ajouter
      final suppliers = [
        {
          'id': 'supplier_1',
          'businessName': 'Marché Central Ouaga',
          'ownerName': 'Amadou Traoré',
          'email': 'contact@marche-central.bf',
          'phone': '+226 25 30 10 20',
          'location': {
            'address': 'Centre-Ville, Ouagadougou',
            'latitude': 12.3656,
            'longitude': -1.5197,
            'city': 'Ouagadougou',
          },
          'businessType': 'market',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_2',
          'businessName': 'Supermarché Aziz',
          'ownerName': 'Aziz Diallo',
          'email': 'aziz.supermarket@bf.com',
          'phone': '+226 25 30 25 30',
          'location': {
            'address': 'Secteur 6, Ouagadougou',
            'latitude': 12.3750,
            'longitude': -1.5150,
            'city': 'Ouagadougou',
          },
          'businessType': 'supermarket',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_3',
          'businessName': 'Coopérative Agricole Nord',
          'ownerName': 'Fatima Ouedraogo',
          'email': 'coop.agricole@bf.com',
          'phone': '+226 25 30 35 35',
          'location': {
            'address': 'Secteur 15, Ouagadougou',
            'latitude': 12.3500,
            'longitude': -1.5300,
            'city': 'Ouagadougou',
          },
          'businessType': 'cooperative',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
      ];

      // Ajouter les fournisseurs
      for (var supplier in suppliers) {
        await _firestore
            .collection('suppliers')
            .doc(supplier['id'] as String)
            .set(supplier);
        print('✅ Fournisseur ajouté: ${supplier['businessName']}');
      }

      print('\n🌱 Ajouter les produits fournisseur...');

      // Produits avec prix pour chaque fournisseur
      final supplierProducts = [
        // Marché Central Ouaga (supplier_1) - 20 produits
        {
          'id': 'supplier_1_prod_riz',
          'supplierId': 'supplier_1',
          'productId': 'prod_riz',
          'price': 800.0,
          'stock': 50,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_arachide',
          'supplierId': 'supplier_1',
          'productId': 'prod_arachide',
          'price': 1200.0,
          'stock': 30,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_tomate',
          'supplierId': 'supplier_1',
          'productId': 'prod_tomate',
          'price': 900.0,
          'stock': 80,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_ananas',
          'supplierId': 'supplier_1',
          'productId': 'prod_ananas',
          'price': 1500.0,
          'stock': 40,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_avocats',
          'supplierId': 'supplier_1',
          'productId': 'prod_avocats',
          'price': 1800.0,
          'stock': 35,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_aubergine',
          'supplierId': 'supplier_1',
          'productId': 'prod_aubergine',
          'price': 600.0,
          'stock': 45,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_citron',
          'supplierId': 'supplier_1',
          'productId': 'prod_citron',
          'price': 2000.0,
          'stock': 55,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_zoomkoom',
          'supplierId': 'supplier_1',
          'productId': 'prod_zoomkoom',
          'price': 700.0,
          'stock': 60,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_lait_fermier',
          'supplierId': 'supplier_1',
          'productId': 'prod_lait_fermier',
          'price': 2700.0,
          'stock': 20,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_1_prod_poulet_cuisse',
          'supplierId': 'supplier_1',
          'productId': 'prod_poulet_cuisse',
          'price': 3800.0,
          'stock': 25,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        // Supermarché Aziz (supplier_2) - 20 produits
        {
          'id': 'supplier_2_prod_riz',
          'supplierId': 'supplier_2',
          'productId': 'prod_riz',
          'price': 950.0,
          'stock': 100,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_lait',
          'supplierId': 'supplier_2',
          'productId': 'prod_lait_fermier',
          'price': 2500.0,
          'stock': 25,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_poulet',
          'supplierId': 'supplier_2',
          'productId': 'prod_poulet_cuisse',
          'price': 3500.0,
          'stock': 15,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_tomate',
          'supplierId': 'supplier_2',
          'productId': 'prod_tomate',
          'price': 850.0,
          'stock': 70,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_ananas',
          'supplierId': 'supplier_2',
          'productId': 'prod_ananas',
          'price': 1600.0,
          'stock': 30,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_avocats',
          'supplierId': 'supplier_2',
          'productId': 'prod_avocats',
          'price': 2000.0,
          'stock': 25,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_aubergine',
          'supplierId': 'supplier_2',
          'productId': 'prod_aubergine',
          'price': 700.0,
          'stock': 50,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_citron',
          'supplierId': 'supplier_2',
          'productId': 'prod_citron',
          'price': 2200.0,
          'stock': 45,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_zoomkoom',
          'supplierId': 'supplier_2',
          'productId': 'prod_zoomkoom',
          'price': 750.0,
          'stock': 55,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_2_prod_arachide',
          'supplierId': 'supplier_2',
          'productId': 'prod_arachide',
          'price': 1100.0,
          'stock': 40,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        // Coopérative Agricole Nord (supplier_3) - 20 produits
        {
          'id': 'supplier_3_prod_sorgho',
          'supplierId': 'supplier_3',
          'productId': 'prod_sorgho',
          'price': 700.0,
          'stock': 120,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_arachide',
          'supplierId': 'supplier_3',
          'productId': 'prod_arachide',
          'price': 1000.0,
          'stock': 60,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_riz',
          'supplierId': 'supplier_3',
          'productId': 'prod_riz',
          'price': 750.0,
          'stock': 80,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_tomate',
          'supplierId': 'supplier_3',
          'productId': 'prod_tomate',
          'price': 800.0,
          'stock': 100,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_ananas',
          'supplierId': 'supplier_3',
          'productId': 'prod_ananas',
          'price': 1400.0,
          'stock': 50,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_avocats',
          'supplierId': 'supplier_3',
          'productId': 'prod_avocats',
          'price': 1700.0,
          'stock': 40,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_aubergine',
          'supplierId': 'supplier_3',
          'productId': 'prod_aubergine',
          'price': 650.0,
          'stock': 60,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_citron',
          'supplierId': 'supplier_3',
          'productId': 'prod_citron',
          'price': 1900.0,
          'stock': 70,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_zoomkoom',
          'supplierId': 'supplier_3',
          'productId': 'prod_zoomkoom',
          'price': 680.0,
          'stock': 90,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
        {
          'id': 'supplier_3_prod_lait_fermier',
          'supplierId': 'supplier_3',
          'productId': 'prod_lait_fermier',
          'price': 2300.0,
          'stock': 30,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        },
      ];

      // Ajouter les produits fournisseur
      for (var product in supplierProducts) {
        await _firestore
            .collection('supplier_products')
            .doc(product['id'] as String)
            .set(product);
        print(
            '✅ Produit fournisseur ajouté: ${product['supplierId']} - ${product['productId']}');
      }

      print('\n🌱 Ajouter les images aux produits...');

      // Ajouter les images
      final productImages = {
        'prod_riz':
            'https://images.unsplash.com/photo-1586080876-f6d39e1e6a4f?w=400',
        'prod_arachide':
            'https://images.unsplash.com/photo-1585329029220-2386d7a50be0?w=400',
        'prod_tomate':
            'https://images.unsplash.com/photo-1571955191872-f8e6f1125a4c?w=400',
        'prod_lait_fermier':
            'https://images.unsplash.com/photo-1563636619-e9143da7851a?w=400',
        'prod_poulet_cuisse':
            'https://images.unsplash.com/photo-1543255785-37d7dd0ed313?w=400',
        'prod_sorgho':
            'https://images.unsplash.com/photo-1585518419759-32b30fcdc8c5?w=400',
        'prod_ananas':
            'https://images.unsplash.com/photo-1599599810694-b5ac4dd64a3d?w=400',
        'prod_zoomkoom':
            'https://images.unsplash.com/photo-1566612394343-c6399e99f981?w=400',
      };

      for (var entry in productImages.entries) {
        await _firestore.collection('products').doc(entry.key).update({
          'imageUrl': entry.value,
        });
        print('✅ Image ajoutée: ${entry.key}');
      }

      print('\n✅ 🌱 Seed data complété avec succès !');
    } catch (e) {
      print('❌ Erreur lors du seed data: $e');
      rethrow;
    }
  }

  /// Supprimer les données de test (pour nettoyer)
  static Future<void> clearSeedData() async {
    print('🗑️ Suppression des données de test...');

    try {
      // Supprimer les fournisseurs
      final suppliers = await _firestore.collection('suppliers').get();
      for (var doc in suppliers.docs) {
        await doc.reference.delete();
      }

      // Supprimer les produits fournisseur
      final products = await _firestore.collection('supplier_products').get();
      for (var doc in products.docs) {
        await doc.reference.delete();
      }

      print('✅ Données de test supprimées');
    } catch (e) {
      print('❌ Erreur lors de la suppression: $e');
      rethrow;
    }
  }
}
