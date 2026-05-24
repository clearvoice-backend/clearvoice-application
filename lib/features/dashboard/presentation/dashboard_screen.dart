import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math' as math;
import '../../../shared/widgets/glass_card.dart';
import '../../history/presentation/history_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../data/dashboard_repository.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onStartConversion;
  const DashboardScreen({super.key, this.onStartConversion});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final _repo = DashboardRepository();

  // Données utilisateur
  String _fullName    = '';
  String _initial     = '?';
  int?   _intellScore = null;
  String? _trend      = null;
  bool   _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadData();
  }

  Future<void> _loadData() async {
    final userData    = await _repo.getUserData();
    final intellData  = await _repo.getIntelligibilityScore();
    if (!mounted) return;
    setState(() {
      _fullName    = userData['fullName'] as String;
      _initial     = userData['initial']  as String;
      _intellScore = intellData['score']  as int?;
      _trend       = intellData['trend']  as String?;
      _loadingUser = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // Description du score d'intelligibilité
  String _intellLevelLabel(int score) {
    if (score >= 85) return '🟢 Parole normale';
    if (score >= 65) return '🟡 Légère dysarthrie';
    if (score >= 40) return '🟠 Dysarthrie modérée';
    return '🔴 Dysarthrie sévère';
  }

  Color _intellLevelColor(int score) {
    if (score >= 85) return const Color(0xFF16803A);
    if (score >= 65) return const Color(0xFFD97706);
    if (score >= 40) return const Color(0xFFE07B53);
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final scoreText = _intellScore != null ? '$_intellScore%' : '--';
    final progress  = _intellScore != null ? _intellScore! / 100.0 : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Header ───────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _loadingUser
                              ? Container(
                                  width: 160, height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                )
                              : Text(
                                  'Bonjour, ${_fullName.split(' ').first} 👋',
                                  style: const TextStyle(
                                    color: Color(0xFF2C3E50),
                                    fontSize: 26,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                          const SizedBox(height: 4),
                          const Text(
                            'Comment vous sentez-vous aujourd\'hui ?',
                            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Avatar → clic ouvre le profil
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      ),
                      child: Container(
                        width: 52, height: 52,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: _loadingUser
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Text(
                                  _initial,
                                  style: const TextStyle(
                                    color: Color(0xFFFFF8F0),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Intelligibilité vocale ────────────────────────────────
                GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'INTELLIGIBILITÉ VOCALE',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              scoreText,
                              style: const TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (_intellScore == null)
                              const Text(
                                'Faites une analyse pour obtenir votre score',
                                style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                              )
                            else ...[
                              // Description du niveau
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _intellLevelColor(_intellScore!).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _intellLevelLabel(_intellScore!),
                                  style: TextStyle(
                                    color: _intellLevelColor(_intellScore!),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_trend != null)
                                Row(children: [
                                  Icon(
                                    _trend!.startsWith('+') ? Icons.trending_up
                                        : _trend!.startsWith('-') ? Icons.trending_down
                                        : Icons.trending_flat,
                                    color: _trend!.startsWith('+') ? const Color(0xFF34A853)
                                        : _trend!.startsWith('-') ? const Color(0xFFE53E3E)
                                        : const Color(0xFF4FC3F7),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _trend!,
                                      style: TextStyle(
                                        color: _trend!.startsWith('+') ? const Color(0xFF34A853)
                                            : _trend!.startsWith('-') ? const Color(0xFFE53E3E)
                                            : const Color(0xFF4FC3F7),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ]),
                            ],
                          ],
                        ),
                      ),
                      CustomPaint(
                        size: const Size(112, 112),
                        painter: CircularProgressPainter(progress: progress),
                        child: SizedBox(
                          width: 112, height: 112,
                          child: Center(
                            child: Text(
                              scoreText,
                              style: const TextStyle(
                                color: Color(0xFF2C3E50),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Bouton principal conversion ───────────────────────────
                GestureDetector(
                  onTap: widget.onStartConversion,
                  child: GlassCard(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF34A853).withOpacity(0.15),
                        const Color(0xFF4FC3F7).withOpacity(0.15),
                      ],
                    ),
                    borderColor: const Color(0xFF34A853).withOpacity(0.3),
                    child: Column(children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) => Transform.scale(
                          scale: 1.0 + (_pulseController.value * 0.05),
                          child: Container(
                            width: 96, height: 96,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF34A853).withOpacity(
                                      0.7 * _pulseController.value),
                                  blurRadius: 20 * _pulseController.value,
                                  spreadRadius: 10 * _pulseController.value,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.mic,
                                color: Color(0xFFFFF8F0), size: 48),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Appuyez pour clarifier ma voix',
                        style: TextStyle(
                            color: Color(0xFF2C3E50),
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'L\'IA transformera votre voix en temps réel',
                        style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Sessions récentes ─────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sessions récentes',
                      style: TextStyle(
                          color: Color(0xFF2C3E50),
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HistoryScreen()),
                      ),
                      child: const Text('Tout voir',
                          style: TextStyle(
                              color: Color(0xFF34A853), fontSize: 14)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _RecentSessionsWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sessions récentes depuis Supabase ────────────────────────────────────────
class _RecentSessionsWidget extends StatefulWidget {
  @override
  State<_RecentSessionsWidget> createState() => _RecentSessionsWidgetState();
}

class _RecentSessionsWidgetState extends State<_RecentSessionsWidget> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final supabase = Supabase.instance.client;
      final userId   = supabase.auth.currentUser?.id;
      if (userId == null) { setState(() => _loading = false); return; }

      final List<Map<String, dynamic>> all = [];

      // Conversions
      try {
        final r = await supabase
            .from('conversion_sessions')
            .select('id, created_at, duree')
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(3);
        for (final s in r) {
          all.add({'type': 'conversion', 'created_at': s['created_at'], 'duree': s['duree']});
        }
      } catch (_) {}

      // Détections
      try {
        final r = await supabase
            .from('detection_sessions')
            .select('id, created_at, niveau')
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(3);
        for (final s in r) {
          all.add({'type': 'detection', 'created_at': s['created_at'], 'niveau': s['niveau']});
        }
      } catch (_) {}

      all.sort((a, b) => b['created_at'].compareTo(a['created_at']));
      if (mounted) setState(() { _sessions = all.take(5).toList(); _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox(height: 80,
        child: Center(child: CircularProgressIndicator(color: Color(0xFF34A853))));

    if (_sessions.isEmpty) return GlassCard(
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Aucune session pour l\'instant',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
        ),
      ),
    );

    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _sessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final s    = _sessions[index];
          final type = s['type'] as String;
          final raw = s['created_at'] as String;
          // DateTime.parse gère tous les formats ISO 8601 incluant +03, +03:00, Z
          final dt  = (DateTime.tryParse(raw.replaceFirst(' ', 'T')) ?? DateTime.now()).toUtc();
          final timeStr = '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
          final label   = type == 'conversion' ? 'Converti' : (s['niveau'] ?? 'Analysé');

          return GlassCard(
            child: SizedBox(
              width: 140,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: type == 'conversion'
                          ? [const Color(0xFF34A853).withOpacity(0.2), const Color(0xFF4FC3F7).withOpacity(0.2)]
                          : [const Color(0xFF4FC3F7).withOpacity(0.2), const Color(0xFF9C27B0).withOpacity(0.2)]),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      type == 'conversion' ? Icons.graphic_eq_rounded : Icons.analytics_rounded,
                      color: type == 'conversion' ? const Color(0xFF34A853) : const Color(0xFF4FC3F7),
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                ]),
                const SizedBox(height: 12),
                Text(type == 'conversion' ? 'Conversion' : 'Détection',
                    style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(timeStr, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3F7).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(label,
                      style: const TextStyle(
                          color: Color(0xFF4FC3F7), fontSize: 10, fontWeight: FontWeight.w500)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ── CircularProgressPainter ──────────────────────────────────────────────────
class CircularProgressPainter extends CustomPainter {
  final double progress;
  CircularProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFF6B7280).withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(CircularProgressPainter old) => old.progress != progress;
}