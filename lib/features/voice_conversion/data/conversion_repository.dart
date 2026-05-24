import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../api_service.dart';

class ConversionRepository {
  final _supabase = Supabase.instance.client;

  // ── Conversion via HuggingFace ────────────────────────────────────────────
  Future<Map<String, dynamic>> convertAudio(File audioFile) async {
    try {
      final response = await ApiService.convertAudio(audioFile);
      if (response == null) {
        return {'success': false, 'message': 'Impossible de contacter le serveur.'};
      }
      if (response.statusCode == 200) {
        return {'success': true, 'bytes': response.bodyBytes, 'message': 'Conversion réussie !'};
      }
      if (response.statusCode == 400) {
        return {'success': false, 'message': 'Audio trop court (minimum 1 seconde).'};
      }
      return {'success': false, 'message': 'Erreur serveur (${response.statusCode}).'};
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // ── Sauvegarder session + upload audio dans Supabase Storage ─────────────
  Future<bool> saveSession({
    required File originalFile,
    required File convertedFile,
    required double dureeSeconds,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('[SAVE] Utilisateur non connecté');
        return false;
      }
      print('[SAVE] User OK: ${user.id}');

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final userId    = user.id;

      // ── 1. Upload audio original ─────────────────────────────────────────
      String originalUrl = '';
      try {
        final originalFileName = '$userId/original_$timestamp.wav';
        print('[SAVE] Upload original: $originalFileName');
        await _supabase.storage
            .from('audio-originaux')
            .upload(
              originalFileName,
              originalFile,
              fileOptions: const FileOptions(contentType: 'audio/wav', upsert: true),
            );
        originalUrl = _supabase.storage
            .from('audio-originaux')
            .getPublicUrl(originalFileName);
        print('[SAVE] Original OK: $originalUrl');
      } catch (e) {
        print('[SAVE] Erreur upload original: $e');
        originalUrl = originalFile.path.split('/').last;
      }

      // ── 2. Upload audio converti ─────────────────────────────────────────
      String convertedUrl = '';
      try {
        final convertedFileName = '$userId/converted_$timestamp.wav';
        print('[SAVE] Upload converti: $convertedFileName');
        await _supabase.storage
            .from('audio-resultats')
            .upload(
              convertedFileName,
              convertedFile,
              fileOptions: const FileOptions(contentType: 'audio/wav', upsert: true),
            );
        convertedUrl = _supabase.storage
            .from('audio-resultats')
            .getPublicUrl(convertedFileName);
        print('[SAVE] Converti OK: $convertedUrl');
      } catch (e) {
        print('[SAVE] Erreur upload converti: $e');
        convertedUrl = convertedFile.path.split('/').last;
      }

      // ── 3. Insert en base ─────────────────────────────────────────────────
      print('[SAVE] Insert conversion_sessions...');
      await _supabase.from('conversion_sessions').insert({
        'user_id':        userId,
        'audio_original': originalUrl,
        'audio_converti': convertedUrl,
        'duree':          dureeSeconds,
        'created_at':     DateTime.now().toIso8601String(),
      });
      print('[SAVE] Session sauvegardée !');
      return true;

    } catch (e, stack) {
      print('[SAVE ERROR] $e');
      print('[SAVE STACK] $stack');
      return false;
    }
  }
}