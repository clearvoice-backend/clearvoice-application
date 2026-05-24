import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/widgets/glass_card.dart';
import '../domain/history_models.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistorySessionModel> _sessions = [];
  bool _isLoading = true;
  String _selectedFilter = 'Tout';
  final AudioPlayer _player = AudioPlayer();
  String? _currentlyPlaying;
  bool _isLoadingAudio = false;

  final List<String> _filters = ['Tout', 'Conversion', 'Détection', 'TTS', 'Entraînement'];

  @override
  void initState() { super.initState(); _loadHistory(); }

  @override
  void dispose() { _player.dispose(); super.dispose(); }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final userId   = supabase.auth.currentUser?.id;
      if (userId == null) { setState(() => _isLoading = false); return; }

      final List<HistorySessionModel> all = [];

      try {
        final r = await supabase.from('conversion_sessions').select().eq('user_id', userId).order('created_at', ascending: false);
        for (final s in r) all.add(HistorySessionModel.fromSupabase({...s, 'type': 'conversion'}));
      } catch (e) { print('[HISTORY] conversions: $e'); }

      try {
        final r = await supabase.from('detection_sessions').select().eq('user_id', userId).order('created_at', ascending: false);
        for (final s in r) all.add(HistorySessionModel.fromSupabase({...s, 'type': 'detection'}));
      } catch (e) { print('[HISTORY] detections: $e'); }

      try {
        final r = await supabase.from('tts_sessions').select().eq('user_id', userId).order('created_at', ascending: false);
        for (final s in r) all.add(HistorySessionModel.fromSupabase({...s, 'type': 'tts'}));
      } catch (e) { print('[HISTORY] tts: $e'); }

      try {
        final r = await supabase.from('training_sessions').select().eq('user_id', userId).order('created_at', ascending: false);
        for (final s in r) all.add(HistorySessionModel.fromSupabase({...s, 'type': 'training'}));
      } catch (e) { print('[HISTORY] trainings: $e'); }

      all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      setState(() { _sessions = all; _isLoading = false; });
    } catch (e) {
      print('[HISTORY] erreur: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteSession(HistorySessionModel session) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer cette session ?',
            style: TextStyle(color: Color(0xFF2C3E50), fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text('Cette action supprimera la session et ses fichiers audio définitivement.',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler', style: TextStyle(color: Color(0xFF6B7280)))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE07B53),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final supabase = Supabase.instance.client;

      if (session.audioOriginalUrl.isNotEmpty) {
        final path = _extractStoragePath(session.audioOriginalUrl, 'audio-originaux');
        if (path != null) {
          try { await supabase.storage.from('audio-originaux').remove([path]); } catch (_) {}
        }
      }
      if (session.audioConvertedUrl.isNotEmpty) {
        final path = _extractStoragePath(session.audioConvertedUrl, 'audio-resultats');
        if (path != null) {
          try { await supabase.storage.from('audio-resultats').remove([path]); } catch (_) {}
        }
      }

      final table = _tableForType(session.type);
      await supabase.from(table).delete().eq('id', session.id);
      setState(() => _sessions.removeWhere((s) => s.id == session.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Session supprimée'),
          backgroundColor: Color(0xFF34A853),
          duration: Duration(seconds: 2),
        ));
      }
    } catch (e) {
      print('[DELETE] Erreur: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erreur suppression: $e'),
          backgroundColor: const Color(0xFFE07B53),
        ));
      }
    }
  }

  String _tableForType(String type) {
    switch (type) {
      case 'conversion': return 'conversion_sessions';
      case 'detection':  return 'detection_sessions';
      case 'tts':        return 'tts_sessions';
      case 'training':   return 'training_sessions';
      default:           return 'conversion_sessions';
    }
  }

  String? _extractStoragePath(String url, String bucket) {
    try {
      final marker = '/object/public/$bucket/';
      final idx = url.indexOf(marker);
      if (idx == -1) return null;
      return url.substring(idx + marker.length);
    } catch (_) { return null; }
  }

  Future<String?> _getSignedUrl(String publicUrl, String bucket) async {
    try {
      final path = _extractStoragePath(publicUrl, bucket);
      if (path == null) return publicUrl;
      return await Supabase.instance.client.storage.from(bucket).createSignedUrl(path, 3600);
    } catch (e) {
      print('[AUDIO] Erreur URL signée: $e');
      return publicUrl;
    }
  }

  String _getBucket(String url) {
    if (url.contains('audio-originaux')) return 'audio-originaux';
    if (url.contains('audio-resultats')) return 'audio-resultats';
    return 'audio-originaux';
  }

  void _playAudio(String publicUrl, String id) async {
    if (_isLoadingAudio) return;
    if (_currentlyPlaying == id) {
      await _player.stop();
      setState(() => _currentlyPlaying = null);
      return;
    }
    setState(() { _isLoadingAudio = true; _currentlyPlaying = id; });
    try {
      await _player.stop();
      final bucket    = _getBucket(publicUrl);
      final signedUrl = await _getSignedUrl(publicUrl, bucket);
      if (signedUrl == null) throw Exception('URL introuvable');

      final tempDir   = await getTemporaryDirectory();
      final fileName  = 'audio_${id.replaceAll('/', '_')}.wav';
      final localFile = File('${tempDir.path}/$fileName');

      if (!await localFile.exists()) {
        final response = await http.get(Uri.parse(signedUrl)).timeout(const Duration(seconds: 60));
        if (response.statusCode != 200) throw Exception('Téléchargement échoué (${response.statusCode})');
        await localFile.writeAsBytes(response.bodyBytes);
      }

      await _player.play(DeviceFileSource(localFile.path));
      _player.onPlayerComplete.listen((_) { if (mounted) setState(() => _currentlyPlaying = null); });
    } catch (e) {
      print('[AUDIO] Erreur: $e');
      if (mounted) {
        setState(() => _currentlyPlaying = null);
        final msg = e.toString().contains('404') || e.toString().contains('not_found')
            ? 'Fichier audio non disponible'
            : 'Erreur lecture audio';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFE07B53),
            duration: const Duration(seconds: 2)));
      }
    } finally {
      if (mounted) setState(() => _isLoadingAudio = false);
    }
  }

  List<HistorySessionModel> get _filteredSessions {
    if (_selectedFilter == 'Tout') return _sessions;
    final map = {'Conversion': 'conversion', 'Détection': 'detection', 'TTS': 'tts', 'Entraînement': 'training'};
    return _sessions.where((s) => s.type == map[_selectedFilter]).toList();
  }

  List<HistoryStatModel> get _stats => [
    HistoryStatModel(value: _sessions.length.toString(), label: 'Sessions', icon: Icons.library_music_rounded),
    HistoryStatModel(value: _sessions.where((s) => s.type == 'conversion').length.toString(), label: 'Conversions', icon: Icons.trending_up_rounded),
    HistoryStatModel(value: _sessions.where((s) => s.type == 'detection').length.toString(), label: 'Analyses', icon: Icons.analytics_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF34A853)))
            : RefreshIndicator(
                onRefresh: _loadHistory,
                color: const Color(0xFF34A853),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFDCE7F0)),
                                  boxShadow: [BoxShadow(
                                      color: const Color(0xFF2C3E50).withOpacity(0.08),
                                      blurRadius: 18, offset: const Offset(0, 6))]),
                              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2C3E50)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Historique', style: TextStyle(color: Color(0xFF2C3E50), fontSize: 28, fontWeight: FontWeight.w700)),
                            SizedBox(height: 4),
                            Text('Toutes vos activités vocales', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
                          ])),
                          GestureDetector(
                            onTap: _loadHistory,
                            child: Container(width: 42, height: 42,
                              decoration: BoxDecoration(
                                  color: const Color(0xFF34A853).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(14)),
                              child: const Icon(Icons.refresh_rounded, color: Color(0xFF34A853))),
                          ),
                        ]),
                        const SizedBox(height: 24),

                        GlassCard(child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: _stats.map((s) => _HistoryStat(value: s.value, label: s.label, icon: s.icon)).toList(),
                        )),
                        const SizedBox(height: 24),

                        SizedBox(height: 36, child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final filter = _filters[index];
                            final isSelected = _selectedFilter == filter;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedFilter = filter),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: isSelected ? const LinearGradient(colors: [Color(0xFF34A853), Color(0xFF4FC3F7)]) : null,
                                  color: isSelected ? null : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFDCE7F0)),
                                ),
                                child: Text(filter, style: TextStyle(
                                    color: isSelected ? Colors.white : const Color(0xFF6B7280),
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                              ),
                            );
                          },
                        )),
                        const SizedBox(height: 16),

                        Text('${_filteredSessions.length} activité${_filteredSessions.length > 1 ? 's' : ''}',
                            style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),

                        if (_filteredSessions.isEmpty)
                          Center(child: Padding(padding: const EdgeInsets.all(40),
                            child: Column(children: [
                              Icon(Icons.history, size: 60, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text('Aucune activité', style: TextStyle(color: Colors.grey[500])),
                            ])))
                        else
                          ..._filteredSessions.map((session) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _HistorySessionCard(
                              session:            session,
                              isPlayingOriginal:  _currentlyPlaying == 'orig_${session.id}',
                              isPlayingConverted: _currentlyPlaying == 'conv_${session.id}',
                              isLoadingAudio:     _isLoadingAudio && (_currentlyPlaying == 'orig_${session.id}' || _currentlyPlaying == 'conv_${session.id}'),
                              onPlayOriginal:  session.audioOriginalUrl.isNotEmpty  ? () => _playAudio(session.audioOriginalUrl,  'orig_${session.id}') : null,
                              onPlayConverted: session.audioConvertedUrl.isNotEmpty ? () => _playAudio(session.audioConvertedUrl, 'conv_${session.id}') : null,
                              onDelete: () => _deleteSession(session),
                            ),
                          )),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _HistoryStat extends StatelessWidget {
  final String value; final String label; final IconData icon;
  const _HistoryStat({required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(width: 46, height: 46,
        decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF34A853), Color(0xFF4FC3F7)]),
            shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22)),
    const SizedBox(height: 10),
    Text(value, style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 22, fontWeight: FontWeight.w700)),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
  ]);
}

class _HistorySessionCard extends StatelessWidget {
  final HistorySessionModel session;
  final bool isPlayingOriginal, isPlayingConverted, isLoadingAudio;
  final VoidCallback? onPlayOriginal, onPlayConverted, onDelete;

  const _HistorySessionCard({
    required this.session,
    required this.isPlayingOriginal,
    required this.isPlayingConverted,
    required this.isLoadingAudio,
    this.onPlayOriginal,
    this.onPlayConverted,
    this.onDelete,
  });

  IconData get _typeIcon {
    switch (session.type) {
      case 'conversion': return Icons.graphic_eq_rounded;
      case 'detection':  return Icons.analytics_rounded;
      case 'tts':        return Icons.record_voice_over_rounded;
      case 'training':   return Icons.fitness_center_rounded;
      default:           return Icons.mic_rounded;
    }
  }

  // ── Couleur selon le type ET le niveau (pour détection) ──────────────────
  Color get _typeColor {
    if (session.type == 'detection') {
      // Couleur selon le niveau de dysarthrie
      final niv = session.status.toLowerCase();
      if (niv.contains('léger') || niv.contains('leger')) return const Color(0xFF34A853); // vert
      if (niv.contains('modéré') || niv.contains('modere')) return const Color(0xFFF59E0B); // jaune/orange
      if (niv.contains('sévère') || niv.contains('severe')) return const Color(0xFFE53E3E); // rouge
      return const Color(0xFF4FC3F7);
    }
    switch (session.type) {
      case 'conversion': return const Color(0xFF34A853);
      case 'tts':        return const Color(0xFFE07B53);
      case 'training':   return const Color(0xFF9C27B0);
      default:           return const Color(0xFF34A853);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Icône
          Container(width: 48, height: 48,
              decoration: BoxDecoration(color: _typeColor.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(_typeIcon, color: _typeColor, size: 24)),
          const SizedBox(width: 12),

          // Titre + date + score
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(session.title,
                  style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.access_time_rounded, color: Color(0xFF6B7280), size: 13),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(session.date,
                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
              if (session.score != '--') ...[
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.speed_rounded, color: Color(0xFF34A853), size: 13),
                  const SizedBox(width: 4),
                  Text(session.score,
                      style: const TextStyle(color: Color(0xFF34A853), fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ],
            ]),
          ),

          // Badge statut — largeur fixe pour éviter overflow
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            constraints: const BoxConstraints(maxWidth: 68),
            decoration: BoxDecoration(
                color: _typeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20)),
            child: Text(session.status,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(color: _typeColor, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 6),

          // Bouton suppression
          GestureDetector(
            onTap: onDelete,
            child: Container(width: 34, height: 34,
                decoration: BoxDecoration(
                    color: const Color(0xFFE07B53).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE07B53), size: 18)),
          ),
        ]),

        // Boutons audio
        if (onPlayOriginal != null || onPlayConverted != null) ...[
          const SizedBox(height: 12),
          Row(children: [
            if (onPlayOriginal != null)
              Expanded(child: _AudioButton(
                  label: 'Original', icon: Icons.mic,
                  isPlaying: isPlayingOriginal,
                  isLoading: isLoadingAudio && isPlayingOriginal,
                  onTap: onPlayOriginal!, color: const Color(0xFFE07B53))),
            if (onPlayOriginal != null && onPlayConverted != null) const SizedBox(width: 8),
            if (onPlayConverted != null)
              Expanded(child: _AudioButton(
                  label: 'Converti IA', icon: Icons.auto_awesome,
                  isPlaying: isPlayingConverted,
                  isLoading: isLoadingAudio && isPlayingConverted,
                  onTap: onPlayConverted!, color: const Color(0xFF4FC3F7))),
          ]),
        ],
      ]),
    );
  }
}

class _AudioButton extends StatelessWidget {
  final String label; final IconData icon;
  final bool isPlaying, isLoading;
  final VoidCallback onTap; final Color color;

  const _AudioButton({required this.label, required this.icon, required this.isPlaying,
    required this.isLoading, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (isLoading)
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: color, strokeWidth: 2))
        else
          Icon(isPlaying ? Icons.stop_rounded : icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(isLoading ? 'Chargement...' : (isPlaying ? 'Arrêter' : label),
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}