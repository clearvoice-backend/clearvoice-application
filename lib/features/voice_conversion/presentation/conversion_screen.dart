import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../../shared/widgets/glass_card.dart';
import '../data/conversion_repository.dart';

class VoiceConversionScreen extends StatefulWidget {
  const VoiceConversionScreen({super.key});

  @override
  State<VoiceConversionScreen> createState() => _VoiceConversionScreenState();
}

class _VoiceConversionScreenState extends State<VoiceConversionScreen>
    with TickerProviderStateMixin {
  bool _isPlayingOriginal = false;
  bool _isPlayingClarified = false;
  bool _isConverting = false;
  bool _conversionDone = false;
  bool _sessionSaved = false;

  String? selectedAudioPath;
  String? selectedAudioName;
  String? audioSource;
  String? processedAudioPath;

  int _regenerationCount = 0;
  int _recordingDurationSeconds = 0;
  int _lastRecordedDurationSeconds = 0;

  late List<AnimationController> _barControllers;
  late AnimationController _loadingController;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final _repo = ConversionRepository();
  bool _isRecording = false;
  Directory? _recordingDirectory;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _initializeRecordingDirectory();

    _barControllers = List.generate(
      40,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 500 + (index * 50)),
      )..repeat(reverse: true),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  Future<void> _initializeRecordingDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/clearvoice_recordings');

      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      _recordingDirectory = dir;
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation du dossier audio : $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    for (var controller in _barControllers) {
      controller.dispose();
    }
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    setState(() {
      _recordingDurationSeconds = 0;
    });
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _recordingDurationSeconds++;
      });
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _playOriginal() {
    if (selectedAudioPath != null) {
      _audioPlayer.play(DeviceFileSource(selectedAudioPath!));
      setState(() => _isPlayingOriginal = true);
      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) setState(() => _isPlayingOriginal = false);
      });
    }
  }

  void _playConverted() {
    if (processedAudioPath != null) {
      _audioPlayer.play(DeviceFileSource(processedAudioPath!));
      setState(() => _isPlayingClarified = true);
      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) setState(() => _isPlayingClarified = false);
      });
    }
  }

  void _startConversion() async {
    if (selectedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez enregistrer votre voix ou importer un audio'),
          backgroundColor: Color(0xFFE07B53),
        ),
      );
      return;
    }

    setState(() => _isConverting = true);

    final file = File(selectedAudioPath!);
    final result = await _repo.convertAudio(file);

    if (!mounted) return;

    if (result['success'] == true) {
      final appDir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${appDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.wav';
      await File(outputPath).writeAsBytes(result['bytes'] as List<int>);

      setState(() {
        _isConverting = false;
        _conversionDone = true;
        processedAudioPath = outputPath;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conversion réussie !'),
          backgroundColor: Color(0xFF34A853),
        ),
      );
    } else {
      setState(() => _isConverting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Erreur inconnue'),
          backgroundColor: const Color(0xFFE07B53),
        ),
      );
    }
  }

  Future<void> _recordVoice() async {
    final status = await Permission.microphone.request();

    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permission microphone refusée'),
          backgroundColor: Color(0xFFE07B53),
        ),
      );
      return;
    }

    try {
      if (!_isRecording) {
        final hasRecorderPermission = await _audioRecorder.hasPermission();
        if (!hasRecorderPermission) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permission microphone non disponible'),
              backgroundColor: Color(0xFFE07B53),
            ),
          );
          return;
        }

        if (_recordingDirectory == null) {
          await _initializeRecordingDirectory();
        }

        final directory = _recordingDirectory;
        if (directory == null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible de préparer le dossier audio'),
              backgroundColor: Color(0xFFE07B53),
            ),
          );
          return;
        }

        final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.wav';
        final recordingPath = '${directory.path}/$fileName';

        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 16000,
            numChannels: 1,
          ),
          path: recordingPath,
        );

        _startRecordingTimer();

        if (!mounted) return;
        setState(() {
          _isRecording = true;
          selectedAudioPath = null;
          selectedAudioName = null;
          audioSource = null;
          _conversionDone = false;
          _sessionSaved = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enregistrement en cours...'),
            backgroundColor: Color(0xFF34A853),
          ),
        );
      } else {
        final recordedDuration = _recordingDurationSeconds;
        final path = await _audioRecorder.stop();
        _stopRecordingTimer();

        if (path != null && path.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _isRecording = false;
            _lastRecordedDurationSeconds = recordedDuration;
            selectedAudioPath = path;
            selectedAudioName = path.split('/').last;
            audioSource = 'recorded';
            _conversionDone = false;
            _sessionSaved = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Voix enregistrée (${_formatDuration(_lastRecordedDurationSeconds)})',
              ),
              backgroundColor: const Color(0xFF34A853),
            ),
          );
        } else {
          if (!mounted) return;
          setState(() {
            _isRecording = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur lors de l'arrêt de l'enregistrement"),
              backgroundColor: Color(0xFFE07B53),
            ),
          );
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur d'enregistrement: $e"),
          backgroundColor: const Color(0xFFE07B53),
        ),
      );
    }
  }

  Future<void> pickAudioFile() async {
    if (_isRecording) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;

    setState(() {
      selectedAudioPath = file.path ?? file.name;
      selectedAudioName = file.name;
      audioSource = 'imported';
      _lastRecordedDurationSeconds = 0;
      _conversionDone = false;
      _sessionSaved = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Audio importé : ${file.name}'),
        backgroundColor: const Color(0xFF4FC3F7),
      ),
    );
  }

  void _regenerateConversion() {
    if (selectedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir un audio avant de régénérer'),
          backgroundColor: Color(0xFFE07B53),
        ),
      );
      return;
    }

    setState(() {
      _conversionDone = false;
      _sessionSaved = false;
      _regenerationCount++;
    });

    _startConversion();
  }

  // ============================================================
  // FONCTION DE PARTAGE CORRIGÉE (envoie le fichier audio)
  // ============================================================
  void _shareClarifiedVoice() async {
    if (!_conversionDone || processedAudioPath == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Veuillez convertir un audio avant le partage'),
        backgroundColor: Color(0xFFE07B53),
      ),
    );
    return;
  }

  try {
    final File originalFile = File(processedAudioPath!);
    
    // Vérifier la taille du fichier original
    final int originalSize = await originalFile.length();
    print("📁 Fichier original : $originalSize bytes");
    
    if (originalSize < 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fichier audio trop petit. Veuillez reconvertir.')),
      );
      return;
    }
    
    // Copier vers un fichier temporaire dans le cache (plus fiable pour le partage)
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/clearvoice_shared_${DateTime.now().millisecondsSinceEpoch}.wav');
    
    // Copier le contenu
    await originalFile.copy(tempFile.path);
    
    // Vérifier la copie
    final tempSize = await tempFile.length();
    print("📁 Fichier temporaire : $tempSize bytes");
    
    // Partager le fichier temporaire
    await Share.shareXFiles(
      [XFile(tempFile.path)],
      text: '🎤 Voix clarifiée générée avec ClearVoice\n\n'
             '📁 Source : ${selectedAudioName ?? 'audio_original'}\n'
             '⏱️ Durée : ${_formatDuration(_lastRecordedDurationSeconds)}\n\n'
             '📱 Application ClearVoice - Aide aux personnes dysarthriques',
      subject: 'ClearVoice - Voix clarifiée',
    );
    
    // Nettoyer le fichier temporaire après partage (optionnel)
    // (le fichier sera supprimé au prochain redémarrage de l'app)
    
  } catch (e) {
    print("❌ Erreur partage: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erreur lors du partage : $e'),
        backgroundColor: const Color(0xFFE07B53),
      ),
    );
  }
}

  Future<void> _saveSession() async {
    if (selectedAudioPath == null || processedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fichiers audio introuvables'),
          backgroundColor: Color(0xFFE07B53),
        ),
      );
      return;
    }

    final saved = await _repo.saveSession(
      originalFile:  File(selectedAudioPath!),
      convertedFile: File(processedAudioPath!),
      dureeSeconds:  _lastRecordedDurationSeconds.toDouble(),
    );

    if (!mounted) return;
    setState(() => _sessionSaved = saved);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved
            ? 'Session sauvegardée avec succès !'
            : 'Erreur lors de la sauvegarde'),
        backgroundColor:
            saved ? const Color(0xFF4FC3F7) : const Color(0xFFE07B53),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: _isConverting
            ? _buildLoadingScreen()
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Conversion vocale',
                        style: TextStyle(
                          color: Color(0xFF2C3E50),
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Comparez votre voix originale et clarifiée',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Choisir une source audio',
                        style: TextStyle(
                          color: Color(0xFF2C3E50),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAudioSourceCard(
                              title: _isRecording
                                  ? 'Arrêter l’enregistrement'
                                  : 'Enregistrer ma voix',
                              subtitle: _isRecording
                                  ? 'En cours ${_formatDuration(_recordingDurationSeconds)}'
                                  : (audioSource == 'recorded'
                                      ? 'Source sélectionnée'
                                      : 'Utiliser le microphone'),
                              icon:
                                  _isRecording ? Icons.stop_circle : Icons.mic,
                              isSelected:
                                  audioSource == 'recorded' || _isRecording,
                              onTap: _recordVoice,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildAudioSourceCard(
                              title: 'Importer un audio',
                              subtitle: audioSource == 'imported'
                                  ? 'Source sélectionnée'
                                  : 'mp3, wav, m4a, aac',
                              icon: Icons.audio_file,
                              isSelected: audioSource == 'imported',
                              onTap: _isRecording ? null : pickAudioFile,
                            ),
                          ),
                        ],
                      ),
                      if (_isRecording) ...[
                        const SizedBox(height: 12),
                        GlassCard(
                          borderColor:
                              const Color(0xFFE07B53).withOpacity(0.35),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFFE07B53).withOpacity(0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.fiber_manual_record,
                                  color: Color(0xFFE07B53),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Enregistrement en cours...',
                                      style: TextStyle(
                                        color: Color(0xFF2C3E50),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDuration(
                                          _recordingDurationSeconds),
                                      style: const TextStyle(
                                        color: Color(0xFFE07B53),
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Text(
                                'Arrêter',
                                style: TextStyle(
                                  color: Color(0xFFE07B53),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (selectedAudioName != null) ...[
                        const SizedBox(height: 12),
                        GlassCard(
                          borderColor:
                              const Color(0xFF34A853).withOpacity(0.25),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF34A853).withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  audioSource == 'recorded'
                                      ? Icons.mic
                                      : Icons.audio_file,
                                  color: const Color(0xFF34A853),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      audioSource == 'recorded'
                                          ? 'Audio enregistré'
                                          : 'Audio importé',
                                      style: const TextStyle(
                                        color: Color(0xFF2C3E50),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      selectedAudioName!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (audioSource == 'recorded') ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Durée : ${_formatDuration(_lastRecordedDurationSeconds)}',
                                        style: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF34A853),
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (_conversionDone) ...[
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SPECTROGRAMME EN TEMPS RÉEL',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 128,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: List.generate(
                                    40,
                                    (index) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 1),
                                        child: AnimatedBuilder(
                                          animation: _barControllers[index],
                                          builder: (context, child) {
                                            return Container(
                                              height: 128 *
                                                  (0.2 +
                                                      0.8 *
                                                          _barControllers[index]
                                                              .value),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFF34A853),
                                                    Color(0xFF4FC3F7)
                                                  ],
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: GlassCard(
                                borderColor:
                                    const Color(0xFFE07B53).withOpacity(0.3),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFE07B53)
                                                .withOpacity(0.2),
                                            const Color(0xFFE07B53)
                                                .withOpacity(0.1),
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.volume_off,
                                        color: Color(0xFFE07B53),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Avant traitement',
                                      style: TextStyle(
                                        color: Color(0xFF2C3E50),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Audio original',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 11,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    GestureDetector(
                                      onTap: _playOriginal,
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFE07B53),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _isPlayingOriginal
                                              ? Icons.pause
                                              : Icons.play_arrow,
                                          color: Color(0xFF2C3E50),
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GlassCard(
                                borderColor:
                                    const Color(0xFF4FC3F7).withOpacity(0.3),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFF4FC3F7)
                                                .withOpacity(0.2),
                                            const Color(0xFF4FC3F7)
                                                .withOpacity(0.1),
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: const [
                                          Icon(
                                            Icons.volume_up,
                                            color: Color(0xFF4FC3F7),
                                            size: 24,
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: Icon(
                                              Icons.auto_awesome,
                                              color: Color(0xFF34A853),
                                              size: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Après traitement IA',
                                      style: TextStyle(
                                        color: Color(0xFF2C3E50),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Audio amélioré',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 11,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    GestureDetector(
                                      onTap: _playConverted,
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF4FC3F7),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _isPlayingClarified
                                              ? Icons.pause
                                              : Icons.play_arrow,
                                          color: Color(0xFFFFF8F0),
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (!_conversionDone)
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
                              onTap: _isRecording ? null : _startConversion,
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.smart_toy_outlined,
                                      color: Color(0xFFFFF8F0),
                                      size: 24,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Convertir avec IA',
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
                      if (_conversionDone) ...[
                        const SizedBox(height: 24),
                        GlassCard(
                          child: Column(
                            children: [
                              const Text(
                                'Conversion terminée avec succès !',
                                style: TextStyle(
                                  color: Color(0xFF4FC3F7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _regenerationCount == 0
                                    ? 'Version IA générée'
                                    : 'Nouvelle version IA générée ${_regenerationCount + 1}',
                                style: const TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFF4FC3F7)
                                              .withOpacity(0.3),
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: _sessionSaved
                                              ? null
                                              : _saveSession,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  _sessionSaved
                                                      ? Icons.check_circle
                                                      : Icons.save_alt,
                                                  color:
                                                      const Color(0xFF4FC3F7),
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    _sessionSaved
                                                        ? 'Sauvegardée'
                                                        : 'Sauvegarder',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Color(0xFF4FC3F7),
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF34A853),
                                            Color(0xFF4FC3F7),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: _regenerateConversion,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.refresh_rounded,
                                                  color: Color(0xFFFFF8F0),
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    'Refaire',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: Color(0xFFFFF8F0),
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_conversionDone) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF34A853).withOpacity(0.3),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _shareClarifiedVoice,
                              borderRadius: BorderRadius.circular(20),
                              child: const Padding(
                                padding: EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.share_rounded,
                                      color: Color(0xFF34A853),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Partager la voix clarifiée',
                                      style: TextStyle(
                                        color: Color(0xFF34A853),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildAudioSourceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final isStopCard = _isRecording && icon == Icons.stop_circle;

    return GlassCard(
      borderColor: isSelected
          ? const Color(0xFF34A853).withOpacity(0.35)
          : const Color(0xFFDCE7F0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isStopCard
                          ? [const Color(0xFFE07B53), const Color(0xFFFF6B6B)]
                          : [const Color(0xFF34A853), const Color(0xFF4FC3F7)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFFFFF8F0),
                    size: 26,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isStopCard
                        ? const Color(0xFFE07B53)
                        : const Color(0xFF2C3E50),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF34A853)
                        : (isStopCard
                            ? const Color(0xFFE07B53)
                            : const Color(0xFF6B7280)),
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _loadingController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _loadingController.value * 2 * math.pi,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF34A853).withOpacity(0.3),
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF34A853),
                        width: 2,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          const Text(
            'Analyse du signal vocal...',
            style: TextStyle(
              color: Color(0xFF34A853),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Conversion IA en cours...',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Génération de la voix clarifiée...',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            width: 200,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: const Color(0xFF34A853).withOpacity(0.2),
            ),
            child: AnimatedBuilder(
              animation: _loadingController,
              builder: (context, child) {
                return FractionallySizedBox(
                  widthFactor: _loadingController.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF34A853), Color(0xFF4FC3F7)],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}