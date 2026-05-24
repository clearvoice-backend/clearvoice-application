import 'package:flutter/material.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/mock_data.dart';

class VocalTrainingScreen extends StatefulWidget {
  const VocalTrainingScreen({super.key});

  @override
  State<VocalTrainingScreen> createState() => _VocalTrainingScreenState();
}

class _VocalTrainingScreenState extends State<VocalTrainingScreen> {
  double _pronunciationScore = 0;
  bool _isAnalyzing = false;

  @override
  Widget build(BuildContext context) {
    const words = mockTrainingWords;
    const exercises = mockTrainingExercises;



    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Entraînement vocal',
                  style: TextStyle(
                    color: const Color(0xFF2C3E50),
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rééducation guidée par IA',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),

                // Target Phrase
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'PHRASE À RÉPÉTER',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF34A853).withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.volume_up,
                              color: Color(0xFF34A853),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        mockTargetPhrase,
                        style: const TextStyle(
                          color: const Color(0xFF2C3E50),
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // AI Feedback with word-by-word correction
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RETOUR IA - VOTRE PRONONCIATION',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: words.map((word) {
                          final isGood = word.status == 'good';
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isGood
                                  ? const Color(0xFF4FC3F7).withOpacity(0.2)
                                  : const Color(0xFFE07B53).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isGood
                                    ? const Color(0xFF4FC3F7).withOpacity(0.3)
                                    : const Color(0xFFE07B53).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  word.text,
                                  style: TextStyle(
                                    color: isGood
                                        ? const Color(0xFF4FC3F7)
                                        : const Color(0xFFE07B53),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  isGood ? Icons.check_circle : Icons.close,
                                  color: isGood
                                      ? const Color(0xFF4FC3F7)
                                      : const Color(0xFFE07B53),
                                  size: 16,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(
                            Icons.info_outline,
                            color: Color(0xFFE07B53),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Concentrez-vous sur "dort" et "tapis". Essayez d\'articuler plus lentement.',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Pronunciation Score
                GlassCard(
                  child: Column(
                    children: [
                      const Text(
                        'SCORE DE PRONONCIATION',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Prononciation',
                                style: TextStyle(
                                  color: const Color(0xFF2C3E50),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _pronunciationScore > 0
                                    ? '${(_pronunciationScore * 100).toStringAsFixed(0)}%'
                                    : '--',
                                style: TextStyle(
                                  color: _pronunciationScore > 0.7
                                      ? const Color(0xFF4FC3F7)
                                      : _pronunciationScore > 0.4
                                          ? const Color(0xFFE07B53)
                                          : const Color(0xFF6B7280),
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF34A853)
                                        .withOpacity(0.2),
                                    width: 2,
                                  ),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      height: 100,
                                      child: CircularProgressIndicator(
                                        value: _pronunciationScore,
                                        backgroundColor: const Color(0xFF34A853)
                                            .withOpacity(0.1),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _pronunciationScore > 0.7
                                              ? const Color(0xFF4FC3F7)
                                              : _pronunciationScore > 0.4
                                                  ? const Color(0xFFE07B53)
                                                  : const Color(0xFF34A853),
                                        ),
                                        strokeWidth: 3,
                                      ),
                                    ),
                                    Icon(
                                      Icons.mic,
                                      color: const Color(0xFF34A853),
                                      size: 32,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Articulation Guide
                GlassCard(
                  child: Column(
                    children: [
                      const Text(
                        'GUIDE ARTICULATOIRE',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF34A853).withOpacity(0.2),
                              const Color(0xFF4FC3F7).withOpacity(0.2),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: CustomPaint(
                            size: const Size(96, 96),
                            painter: MouthShapePainter(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        mockArticulationGuide,
                        style: const TextStyle(
                          color: const Color(0xFF2C3E50),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Record Button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() => _isAnalyzing = true);
                        Future.delayed(const Duration(seconds: 3), () {
                          if (mounted) {
                            setState(() {
                              _isAnalyzing = false;
                              _pronunciationScore =
                                  (0.55 + (0.35 * (1 - _pronunciationScore)))
                                      .clamp(0.0, 1.0);
                            });
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isAnalyzing)
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    const Color(0xFFFFF8F0).withOpacity(0.8),
                                  ),
                                ),
                              )
                            else
                              const Icon(
                                Icons.mic,
                                color: Color(0xFFFFF8F0),
                                size: 24,
                              ),
                            const SizedBox(width: 12),
                            Text(
                              _isAnalyzing
                                  ? 'Analyse en cours...'
                                  : 'Enregistrer ma prononciation',
                              style: const TextStyle(
                                color: Color(0xFFFFF8F0),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Exercise List
                const Text(
                  'Exercices du jour',
                  style: TextStyle(
                    color: const Color(0xFF2C3E50),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ...exercises.map((exercise) {
                  final completed = exercise.completed;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: completed
                                  ? const Color(0xFF4FC3F7).withOpacity(0.2)
                                  : const Color(0xFF6B7280).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: completed
                                ? const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFF4FC3F7),
                                    size: 20,
                                  )
                                : Center(
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF6B7280),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            exercise.title,
                            style: TextStyle(
                              color: completed
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFF2C3E50),
                              fontSize: 14,
                              decoration:
                                  completed ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MouthShapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Mouth outline
    paint.color = const Color(0xFF34A853);
    final mouthPath = Path()
      ..addOval(Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.8,
        height: size.height * 0.5,
      ));
    canvas.drawPath(mouthPath, paint);

    // Tongue
    paint.color = const Color(0xFF4FC3F7);
    paint.strokeWidth = 3;
    final tonguePath = Path()
      ..moveTo(size.width * 0.3, size.height / 2)
      ..quadraticBezierTo(
        size.width / 2,
        size.height * 0.65,
        size.width * 0.7,
        size.height / 2,
      );
    canvas.drawPath(tonguePath, paint);

    // Reference point
    paint.color = const Color(0xFFE07B53);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.35),
      3,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
