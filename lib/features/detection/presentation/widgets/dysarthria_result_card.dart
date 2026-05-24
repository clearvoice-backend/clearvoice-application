import 'package:flutter/material.dart';

class DysarthriaResultCard extends StatelessWidget {
  final String niveau;
  final String description;
  final int score;
  final int leger;
  final int modere;
  final int severe;
  final String labelBrut;

  const DysarthriaResultCard({
    super.key,
    required this.niveau,
    required this.description,
    required this.score,
    required this.leger,
    required this.modere,
    required this.severe,
    required this.labelBrut,
  });

  // ── Couleur principale selon le niveau ───────────────────────────────────
  Color get _niveauColor {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger')) return const Color(0xFF16803A);   // vert
    if (n.contains('modéré') || n.contains('modere')) return const Color(0xFFD97706); // jaune/orange
    if (n.contains('sévère') || n.contains('severe')) return const Color(0xFFDC2626); // rouge
    return const Color(0xFF16803A);
  }

  // ── Couleur de fond de la bannière ────────────────────────────────────────
  Color get _bannerBg {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger')) return const Color(0xFFDDFBE8);
    if (n.contains('modéré') || n.contains('modere')) return const Color(0xFFFEF3C7);
    if (n.contains('sévère') || n.contains('severe')) return const Color(0xFFFEE2E2);
    return const Color(0xFFDDFBE8);
  }

  // ── Couleur du cercle décoratif ───────────────────────────────────────────
  List<Color> get _circleColors {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger'))   return [const Color(0xFF65F39A), const Color(0xFF3CA086)];
    if (n.contains('modéré') || n.contains('modere')) return [const Color(0xFFFBBF24), const Color(0xFFF59E0B)];
    if (n.contains('sévère') || n.contains('severe')) return [const Color(0xFFF87171), const Color(0xFFDC2626)];
    return [const Color(0xFF65F39A), const Color(0xFF3CA086)];
  }

  // ── Couleur de la barre de confiance ─────────────────────────────────────
  Color get _progressColor {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger'))   return const Color(0xFF16803A);
    if (n.contains('modéré') || n.contains('modere')) return const Color(0xFFD97706);
    if (n.contains('sévère') || n.contains('severe')) return const Color(0xFFDC2626);
    return const Color(0xFF16803A);
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Bannière "Analyse terminée"
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _bannerBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            '✅ Analyse terminée',
            style: TextStyle(color: _niveauColor, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),

      // Corps du résultat
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            bottomLeft:  Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Cercle + niveau + description
          Row(children: [
            Container(
              width: 78, height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _circleColors,
                ),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                niveau,
                style: TextStyle(
                    color: _niveauColor, fontSize: 40, fontWeight: FontWeight.bold),
              ),
              Text(description,
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 16)),
            ])),
          ]),

          const SizedBox(height: 28),

          // Score de confiance
          const Text('Score de confiance',
              style: TextStyle(color: Color(0xFF1F2D44), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: LinearProgressIndicator(
              value:      score / 100,
              minHeight:  22,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
            ),
          ),
          const SizedBox(height: 12),
          Text('$score%',
              style: TextStyle(
                  color: _niveauColor, fontSize: 20, fontWeight: FontWeight.bold)),

          const SizedBox(height: 28),

          // Détail par classe
          const Text('DÉTAIL PAR CLASSE',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 16, letterSpacing: 1.1)),
          const SizedBox(height: 18),

          _ClassProgress(label: 'léger',   value: leger,  color: const Color(0xFF16803A)),
          _ClassProgress(label: 'modéré',  value: modere, color: const Color(0xFFD97706)),
          _ClassProgress(label: 'sévère',  value: severe, color: const Color(0xFFDC2626)),

          const SizedBox(height: 18),

          // Label brut
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
              children: [
                const TextSpan(text: 'Label modèle : '),
                TextSpan(text: labelBrut,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _ClassProgress extends StatelessWidget {
  final String label;
  final int    value;
  final Color  color;

  const _ClassProgress({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        SizedBox(width: 72,
            child: Text(label,
                style: const TextStyle(color: Color(0xFF1F2D44), fontSize: 16))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: LinearProgressIndicator(
              value:           value / 100,
              minHeight:       12,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor:      AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(width: 42,
            child: Text('$value%',
                textAlign: TextAlign.right,
                style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}