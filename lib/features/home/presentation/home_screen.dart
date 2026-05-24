import 'package:flutter/material.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../voice_conversion/presentation/conversion_screen.dart';
import '../../detection/presentation/screens/detection_screen.dart';
import '../../vocal_training/presentation/vocal_training_screen.dart';
import '../../tts_synthesis/presentation/tts_synthesis_screen.dart';
import '../../profile/presentation/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    DashboardScreen(
      onStartConversion: () => setState(() => _currentIndex = 1),
    ),
    const VoiceConversionScreen(),
    const DetectionScreen(),
    const VocalTrainingScreen(),
    const TTSSynthesisScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF).withOpacity(0.95),
          border: const Border(
            top: BorderSide(
              color: Color(0x33DCE7F0),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildNavItem(
                    0,
                    Icons.home_rounded,
                    'Accueil',
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    1,
                    Icons.mic_rounded,
                    'Conversion',
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    2,
                    Icons.analytics_rounded,
                    'Détection',
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    3,
                    Icons.fitness_center_rounded,
                    'Entraînement',
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    4,
                    Icons.volume_up_rounded,
                    'Synthèse',
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    5,
                    Icons.person_rounded,
                    'Profil',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    String label,
  ) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: isActive
                    ? const LinearGradient(
                        colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 19,
                color: isActive
                    ? const Color(0xFFFFF8F0)
                    : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: isActive
                      ? const Color(0xFF34A853)
                      : const Color(0xFF6B7280),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
