import 'package:flutter/material.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/mock_data.dart';

class TTSSynthesisScreen extends StatefulWidget {
  const TTSSynthesisScreen({super.key});

  @override
  State<TTSSynthesisScreen> createState() => _TTSSynthesisScreenState();
}

class _TTSSynthesisScreenState extends State<TTSSynthesisScreen> {
  final TextEditingController _messageController = TextEditingController();

  final quickPhrases = mockQuickPhrases;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  'Synthèse vocale',
                  style: TextStyle(
                    color: const Color(0xFF2C3E50),
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Votre voix personnalisée par IA',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),

                // Voice Avatar
                GlassCard(
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.volume_up,
                          color: Color(0xFFFFF8F0),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Ma voix clonée',
                              style: TextStyle(
                                color: const Color(0xFF2C3E50),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Modèle entraîné sur 45 minutes d\'audio',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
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
                ),
                const SizedBox(height: 24),

                // Text Input
                GlassCard(
                  padding: const EdgeInsets.all(4),
                  child: TextField(
                    controller: _messageController,
                    maxLines: 8,
                    style: const TextStyle(
                      color: const Color(0xFF2C3E50),
                      fontSize: 16,
                      height: 1.5,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Tapez votre message...',
                      hintStyle: TextStyle(
                        color: Color(0xFF6B7280),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(20),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Phrases
                const Text(
                  'PHRASES RAPIDES',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: quickPhrases.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _messageController.text = quickPhrases[index];
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF).withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF6B7280).withOpacity(0.15),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              quickPhrases[index],
                              style: const TextStyle(
                                color: const Color(0xFF2C3E50),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Generate Button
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
                      onTap: _messageController.text.trim().isEmpty
                          ? null
                          : () {},
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.volume_up,
                              color: Color(0xFFFFF8F0),
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Générer la voix',
                              style: TextStyle(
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

                // Share Options
                const Text(
                  'PARTAGER VIA',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildShareCard(
                        icon: Icons.send,
                        label: 'WhatsApp',
                        color: const Color(0xFF25D366),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildShareCard(
                        icon: Icons.email,
                        label: 'Email',
                        color: const Color(0xFFEA4335),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildShareCard(
                        icon: Icons.share,
                        label: 'Autre',
                        color: const Color(0xFF34A853),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShareCard({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return GlassCard(
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.2),
                  color.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: const Color(0xFF2C3E50),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
