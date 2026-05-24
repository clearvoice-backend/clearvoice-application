import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardRepository {
  final _supabase = Supabase.instance.client;

  // ── Données utilisateur depuis profiles ───────────────────────────────────
  Future<Map<String, dynamic>> getUserData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return _defaultData();

      final profile = await _supabase
          .from('profiles')
          .select('nom, email')
          .eq('id', user.id)
          .maybeSingle();

      final nom   = (profile?['nom'] as String?) ?? '';
      final email = (profile?['email'] as String?) ?? user.email ?? '';
      final name  = nom.isNotEmpty ? nom : email.split('@').first;
      final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

      return {
        'fullName': name,
        'initial':  initial,
        'email':    email,
      };
    } catch (e) {
      print('[DASHBOARD] getUserData error: $e');
      return _defaultData();
    }
  }

  // ── Score intelligibilité depuis detection_sessions ───────────────────────
  // Intelligibilité = 100 - (moyenne severity_score / 7 * 100)
  // severity_score : 1 = sain, 7 = sévère
  Future<Map<String, dynamic>> getIntelligibilityScore() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return {'score': null, 'trend': null};

      // Dernières 10 sessions de détection
      final sessions = await _supabase
          .from('detection_sessions')
          .select('severity_score, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(10);

      if (sessions.isEmpty) return {'score': null, 'trend': null};

      // Calcul score actuel (moyenne des 5 dernières)
      final recent = sessions.take(5).toList();
      final avgRecent = recent
          .map((s) => (s['severity_score'] as num).toDouble())
          .reduce((a, b) => a + b) / recent.length;

      final intelligibility = ((1 - (avgRecent - 1) / 6) * 100).clamp(0, 100).round();

      // Tendance : comparer avec les 5 précédentes
      String? trend;
      if (sessions.length > 5) {
        final older = sessions.skip(5).take(5).toList();
        final avgOlder = older
            .map((s) => (s['severity_score'] as num).toDouble())
            .reduce((a, b) => a + b) / older.length;
        final oldIntelligibility = ((1 - (avgOlder - 1) / 6) * 100).clamp(0, 100).round();
        final diff = intelligibility - oldIntelligibility;
        if (diff > 0) trend = '+${diff}% cette semaine';
        else if (diff < 0) trend = '${diff}% cette semaine';
        else trend = 'Stable cette semaine';
      }

      return {'score': intelligibility, 'trend': trend};
    } catch (e) {
      print('[DASHBOARD] getIntelligibilityScore error: $e');
      return {'score': null, 'trend': null};
    }
  }

  Map<String, dynamic> _defaultData() => {
    'fullName': 'Utilisateur',
    'initial':  'U',
    'email':    '',
  };
}