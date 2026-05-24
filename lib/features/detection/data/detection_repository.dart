import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class DetectionRepository {
  final _supabase = Supabase.instance.client;

  static const String _detectionUrl =
      'https://roumaissae-clearvoice-detection.hf.space';

  // ── Analyse dysarthrie via HuggingFace ────────────────────────────────────
  Future<Map<String, dynamic>> analyzeAudio(File audioFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_detectionUrl/detect'),
      );
      request.files.add(
        await http.MultipartFile.fromPath('file', audioFile.path),
      );

      final streamed = await request.send().timeout(
        const Duration(minutes: 3),
      );
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'success':        true,
          'severity_score': (data['severity_score'] as num).toDouble(),
          'niveau':         data['niveau'] as String,
          'description':    data['description'] as String,
          'score':          (data['score'] as num).toDouble(),
          'label_brut':     data['label_brut'] as String,
          'toutes_probs':   data['toutes_probs'] as Map<String, dynamic>,
        };
      }

      return {
        'success': false,
        'message': 'Erreur serveur (${response.statusCode})',
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // ── Upload audio dans Supabase Storage ────────────────────────────────────
  Future<String?> uploadAudio(File audioFile) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName  = '${user.id}/detection_$timestamp.wav';

      await _supabase.storage
          .from('audio-originaux')
          .upload(
            fileName,
            audioFile,
            fileOptions: const FileOptions(contentType: 'audio/wav', upsert: true),
          );

      return _supabase.storage
          .from('audio-originaux')
          .getPublicUrl(fileName);
    } catch (e) {
      print('[DETECTION UPLOAD] Erreur: $e');
      return null;
    }
  }

  // ── Sauvegarder session dans Supabase ─────────────────────────────────────
  Future<bool> saveSession({
    required String audioUrl,
    required double severityScore,
    required String niveau,
    required double confidence,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      await _supabase.from('detection_sessions').insert({
        'user_id':        user.id,
        'audio_url':      audioUrl,
        'severity_score': severityScore,
        'niveau':         niveau,
        'confidence':     confidence,
        'created_at':     DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('[DETECTION SAVE] Erreur: $e');
      return false;
    }
  }
}