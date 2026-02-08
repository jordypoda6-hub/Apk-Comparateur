import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  // Instances Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer l'utilisateur connecté
  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  // Stream pour écouter les changements d'authentification
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // INSCRIPTION
  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role, // 'consumer' ou 'supplier'
    Map<String, dynamic>? location,
  }) async {
    try {
      print('📝 Tentative inscription: $email');

      // Créer le compte Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Compte Firebase créé: ${result.user?.uid}');

      // Créer le document utilisateur dans Firestore
      await _firestore.collection('users').doc(result.user!.uid).set({
        'email': email,
        'name': name,
        'phone': phone,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'location': location,
      });

      print('✅ Document utilisateur créé dans Firestore');
      return null; // null = succès (pas d'erreur)
    } on FirebaseAuthException catch (e) {
      print('❌ Erreur Firebase Auth: ${e.code}');

      // Messages d'erreur en français
      if (e.code == 'weak-password') {
        return 'Le mot de passe est trop faible';
      } else if (e.code == 'email-already-in-use') {
        return 'Cet email est déjà utilisé';
      } else if (e.code == 'invalid-email') {
        return 'Email invalide';
      }
      return 'Erreur lors de l\'inscription';
    } catch (e) {
      print('❌ Erreur inattendue: $e');
      return 'Une erreur est survenue';
    }
  }

  // CONNEXION
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Tentative connexion: $email');

      await _auth.signInWithEmailAndPassword(email: email, password: password);

      print('✅ Connexion réussie');
      return null; // null = succès
    } on FirebaseAuthException catch (e) {
      print('❌ Erreur connexion: ${e.code}');

      if (e.code == 'user-not-found') {
        return 'Aucun compte avec cet email';
      } else if (e.code == 'wrong-password') {
        return 'Mot de passe incorrect';
      } else if (e.code == 'invalid-email') {
        return 'Email invalide';
      }
      return 'Erreur lors de la connexion';
    } catch (e) {
      print('❌ Erreur inattendue: $e');
      return 'Une erreur est survenue';
    }
  }

  // DÉCONNEXION
  Future<void> signOut() async {
    try {
      print('👋 Déconnexion...');
      await _auth.signOut();
      print('✅ Déconnexion réussie');
    } catch (e) {
      print('❌ Erreur déconnexion: $e');
    }
  }

  // RÉCUPÉRER LES DONNÉES UTILISATEUR
  Future<UserModel?> getUserData(String uid) async {
    try {
      print('📥 Récupération données utilisateur: $uid');

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists) {
        print('❌ Utilisateur non trouvé');
        return null;
      }

      print('✅ Données utilisateur récupérées');
      return UserModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Erreur récupération utilisateur: $e');
      return null;
    }
  }

  // VÉRIFIER LE RÔLE DE L'UTILISATEUR
  Future<String?> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists) return null;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      return data['role'];
    } catch (e) {
      print('❌ Erreur récupération rôle: $e');
      return null;
    }
  }

  // METTRE À JOUR LE PROFIL
  Future<String?> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    Map<String, dynamic>? location,
  }) async {
    try {
      print('📝 Mise à jour profil: $uid');

      Map<String, dynamic> updates = {};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (location != null) updates['location'] = location;

      if (updates.isEmpty) {
        return 'Aucune modification à effectuer';
      }

      await _firestore.collection('users').doc(uid).update(updates);

      print('✅ Profil mis à jour');
      return null; // succès
    } catch (e) {
      print('❌ Erreur mise à jour profil: $e');
      return 'Erreur lors de la mise à jour';
    }
  }
}
