import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  // ── URLs des APIs HuggingFace ─────────────────────────────────────────────
  static const String conversionUrl =
      'https://roumaissae-clearvoice-conversion.hf.space';

  // détection → à renseigner quand le Space détection sera déployé
  static const String detectionUrl =
      'https://roumaissae-clearvoice-detection.hf.space';

  // ── Récupérer l'utilisateur Supabase courant ──────────────────────────────
  static User? getCurrentUser() =>
      Supabase.instance.client.auth.currentUser;

  // ── Conversion vocale → HuggingFace ──────────────────────────────────────
  static Future<http.Response?> convertAudio(File audioFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$conversionUrl/convert'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('file', audioFile.path),
      );

      // Timeout 3 min (conversion peut être longue sur CPU)
      final streamed = await request.send().timeout(
        const Duration(minutes: 3),
      );

      return await http.Response.fromStream(streamed);
    } catch (e) {
      return null;
    }
  }

  // ── Détection dysarthrie → HuggingFace ───────────────────────────────────
  static Future<http.Response?> detectDysarthrie(File audioFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$detectionUrl/detect'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('file', audioFile.path),
      );

      final streamed = await request.send().timeout(
        const Duration(minutes: 3),
      );

      return await http.Response.fromStream(streamed);
    } catch (e) {
      return null;
    }
  }
}