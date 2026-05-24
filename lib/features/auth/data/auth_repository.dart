import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/network/supabase_client.dart';

class AuthRepository {
  final _supabase = SupabaseConfig.client;

  // ── Inscription ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String nom,
    required int age,
    required String sexe,
    required String origine,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'nom': nom,
          'age': age,
          'sexe': sexe,
          'origine': origine,
        },
      );

      if (response.user == null) {
        return {'success': false, 'message': 'Erreur lors de la création du compte.'};
      }

      // Créer le profil immédiatement sans attendre le trigger
      await _ensureProfileExists(
        userId: response.user!.id,
        email: email,
        nom: nom,
        age: age,
        sexe: sexe,
        origine: origine,
      );

      final needsConfirmation = response.session == null;
      return {
        'success': true,
        'needsConfirmation': needsConfirmation,
        'message': needsConfirmation
            ? 'Compte créé ! Vérifiez votre email pour confirmer.'
            : 'Compte créé avec succès !',
        'user': response.user,
      };
    } on AuthException catch (e) {
      return {'success': false, 'message': _mapAuthError(e.message)};
    } catch (e) {
      return {'success': false, 'message': 'Une erreur inattendue est survenue.'};
    }
  }

  // ── Connexion ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return {'success': false, 'message': 'Email ou mot de passe incorrect.'};
      }

      // Vérifier et créer le profil si manquant (cas utilisateurs anciens)
      await _ensureProfileExists(
        userId: response.user!.id,
        email: email,
      );

      return {
        'success': true,
        'message': 'Connexion réussie !',
        'user': response.user,
        'session': response.session,
      };
    } on AuthException catch (e) {
      return {'success': false, 'message': _mapAuthError(e.message)};
    } catch (e) {
      return {'success': false, 'message': 'Une erreur inattendue est survenue.'};
    }
  }

  // ── Déconnexion ───────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  bool isSignedIn() => _supabase.auth.currentUser != null;
  User? getCurrentUser() => _supabase.auth.currentUser;

  // ── Créer le profil s'il n'existe pas ────────────────────────────────────
  // Appelé après inscription ET connexion → aucun utilisateur ne peut
  // se retrouver sans profil, même si le trigger Supabase a planté.
  Future<void> _ensureProfileExists({
    required String userId,
    required String email,
    String nom = '',
    int age = 0,
    String sexe = 'homme',
    String origine = '',
  }) async {
    try {
      // Vérifier si le profil existe déjà
      final existing = await _supabase
          .from('profiles')
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      if (existing != null) {
        // Profil existe déjà → rien à faire
        return;
      }

      // Profil manquant → le créer
      print('[PROFILE] Création du profil pour $userId');
      await _supabase.from('profiles').insert({
        'id':      userId,
        'email':   email,
        'nom':     nom,
        'age':     age,
        'sexe':    sexe.isNotEmpty ? sexe : 'homme',
        'origine': origine,
      });
      print('[PROFILE] Profil créé avec succès');
    } catch (e) {
      // Ne jamais bloquer la connexion à cause du profil
      print('[PROFILE] Erreur création profil (ignorée): $e');
    }
  }

  // ── Traduction erreurs Supabase ───────────────────────────────────────────
  String _mapAuthError(String message) {
    if (message.contains('Invalid login credentials')) {
      return 'Email ou mot de passe incorrect.';
    }
    if (message.contains('Email not confirmed')) {
      return 'Veuillez confirmer votre email avant de vous connecter.';
    }
    if (message.contains('User already registered')) {
      return 'Un compte existe déjà avec cet email.';
    }
    if (message.contains('Password should be at least')) {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    }
    if (message.contains('Unable to validate email address')) {
      return 'Adresse email invalide.';
    }
    return message;
  }
}