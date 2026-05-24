import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../../data/detection_repository.dart';
import '../../../../../shared/widgets/glass_card.dart';
import '../widgets/dysarthria_result_card.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  bool _analysisDone  = false;
  bool _isRecording   = false;
  bool _isAnalyzing   = false;
  bool _isSaving      = false;
  bool _sessionSaved  = false;

  String? selectedAudioPath;
  String? selectedAudioName;
  String? audioSource;
  int _recordingDurationSeconds     = 0;
  int _lastRecordedDurationSeconds  = 0;

  // Résultats de l'analyse
  String  _niveau        = '';
  String  _description   = '';
  double  _score         = 0;
  double  _severityScore = 0;
  String  _labelBrut     = '';
  Map<String, dynamic> _toutesProbs = {};

  final AudioRecorder  _audioRecorder = AudioRecorder();
  final _repo = DetectionRepository();
  Directory? _recordingDirectory;
  Timer?     _recordingTimer;

  @override
  void initState() {
    super.initState();
    _initializeRecordingDirectory();
  }

  Future<void> _initializeRecordingDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir    = Directory('${appDir.path}/clearvoice_recordings');
      if (!await dir.exists()) await dir.create(recursive: true);
      _recordingDirectory = dir;
    } catch (e) {
      debugPrint('Erreur init dossier audio : $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    setState(() => _recordingDurationSeconds = 0);
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _recordingDurationSeconds++);
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _recordVoice() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Permission microphone refusée'),
        backgroundColor: Color(0xFFE07B53),
      ));
      return;
    }

    try {
      if (!_isRecording) {
        if (_recordingDirectory == null) await _initializeRecordingDirectory();
        final directory = _recordingDirectory;
        if (directory == null) return;

        final fileName     = 'voice_${DateTime.now().millisecondsSinceEpoch}.wav';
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
          _isRecording      = true;
          selectedAudioPath = null;
          selectedAudioName = null;
          audioSource       = null;
          _analysisDone     = false;
          _sessionSaved     = false;
        });
      } else {
        final recordedDuration = _recordingDurationSeconds;
        final path = await _audioRecorder.stop();
        _stopRecordingTimer();

        if (path != null && path.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _isRecording                 = false;
            _lastRecordedDurationSeconds = recordedDuration;
            selectedAudioPath            = path;
            selectedAudioName            = path.split('/').last;
            audioSource                  = 'recorded';
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Voix enregistrée (${_formatDuration(recordedDuration)})'),
            backgroundColor: const Color(0xFF34A853),
          ));
        } else {
          setState(() => _isRecording = false);
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      if (!mounted) return;
      setState(() => _isRecording = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Erreur d'enregistrement: $e"),
        backgroundColor: const Color(0xFFE07B53),
      ));
    }
  }

  Future<void> _pickAudio() async {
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
      audioSource       = 'imported';
      _analysisDone     = false;
      _sessionSaved     = false;
      _lastRecordedDurationSeconds = 0;
    });
  }

  // ── Analyse réelle via HuggingFace ────────────────────────────────────────
  Future<void> _runAnalysis() async {
    if (selectedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Veuillez enregistrer ou importer un audio'),
        backgroundColor: Color(0xFFE07B53),
      ));
      return;
    }

    setState(() { _isAnalyzing = true; _analysisDone = false; });

    final result = await _repo.analyzeAudio(File(selectedAudioPath!));

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _isAnalyzing   = false;
        _analysisDone  = true;
        _severityScore = result['severity_score'] as double;
        _niveau        = result['niveau'] as String;
        _description   = result['description'] as String;
        _score         = result['score'] as double;
        _labelBrut     = result['label_brut'] as String;
        _toutesProbs   = result['toutes_probs'] as Map<String, dynamic>;
      });
    } else {
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Erreur analyse'),
        backgroundColor: const Color(0xFFE07B53),
      ));
    }
  }

  // ── Sauvegarde session ────────────────────────────────────────────────────
  Future<void> _saveSession() async {
    if (!_analysisDone || selectedAudioPath == null) return;
    setState(() => _isSaving = true);

    // Upload audio
    final audioUrl = await _repo.uploadAudio(File(selectedAudioPath!));

    // Sauvegarder en base
    final saved = await _repo.saveSession(
      audioUrl:      audioUrl ?? selectedAudioName ?? '',
      severityScore: _severityScore,
      niveau:        _niveau,
      confidence:    _score,
    );

    if (!mounted) return;
    setState(() { _isSaving = false; _sessionSaved = saved; });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved ? 'Session sauvegardée !' : 'Erreur sauvegarde'),
      backgroundColor: saved ? const Color(0xFF34A853) : const Color(0xFFE07B53),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Détection dysarthrie',
                style: TextStyle(color: Color(0xFF2C3E50), fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Analysez la clarté de votre parole',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 15)),
              const SizedBox(height: 24),

              const Text('Choisir une source audio',
                style: TextStyle(color: Color(0xFF2C3E50), fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: _buildAudioSourceCard(
                  title: _isRecording ? 'Arrêter' : 'Enregistrer ma voix',
                  subtitle: _isRecording
                      ? 'En cours ${_formatDuration(_recordingDurationSeconds)}'
                      : (audioSource == 'recorded' ? 'Source sélectionnée' : 'Utiliser le microphone'),
                  icon: _isRecording ? Icons.stop_circle : Icons.mic,
                  isSelected: audioSource == 'recorded' || _isRecording,
                  onTap: _recordVoice,
                )),
                const SizedBox(width: 12),
                Expanded(child: _buildAudioSourceCard(
                  title: 'Importer un audio',
                  subtitle: audioSource == 'imported' ? 'Source sélectionnée' : 'mp3, wav, m4a, aac',
                  icon: Icons.audio_file,
                  isSelected: audioSource == 'imported',
                  onTap: _isRecording ? null : _pickAudio,
                )),
              ]),

              if (_isRecording) ...[
                const SizedBox(height: 12),
                GlassCard(
                  borderColor: const Color(0xFFE07B53).withOpacity(0.35),
                  child: Row(children: [
                    Container(width: 40, height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFE07B53).withOpacity(0.14), shape: BoxShape.circle),
                      child: const Icon(Icons.fiber_manual_record, color: Color(0xFFE07B53), size: 22)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Enregistrement en cours...',
                        style: TextStyle(color: Color(0xFF2C3E50), fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(_formatDuration(_recordingDurationSeconds),
                        style: const TextStyle(color: Color(0xFFE07B53), fontSize: 16, fontWeight: FontWeight.bold)),
                    ])),
                  ]),
                ),
              ],

              if (selectedAudioName != null) ...[
                const SizedBox(height: 12),
                GlassCard(
                  borderColor: const Color(0xFF34A853).withOpacity(0.25),
                  child: Row(children: [
                    Container(width: 40, height: 40,
                      decoration: BoxDecoration(color: const Color(0xFF34A853).withOpacity(0.12), shape: BoxShape.circle),
                      child: Icon(audioSource == 'recorded' ? Icons.mic : Icons.audio_file,
                        color: const Color(0xFF34A853), size: 22)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(audioSource == 'recorded' ? 'Audio enregistré' : 'Audio importé',
                        style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(selectedAudioName!, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                      if (audioSource == 'recorded') ...[
                        const SizedBox(height: 2),
                        Text('Durée : ${_formatDuration(_lastRecordedDurationSeconds)}',
                          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
                      ],
                    ])),
                    const Icon(Icons.check_circle, color: Color(0xFF34A853), size: 22),
                  ]),
                ),
              ],

              const SizedBox(height: 24),

              if (!_analysisDone && !_isAnalyzing)
                GlassCard(
                  borderColor: const Color(0xFF34A853).withOpacity(0.25),
                  child: Row(children: const [
                    Icon(Icons.info_outline, color: Color(0xFF34A853), size: 22),
                    SizedBox(width: 12),
                    Expanded(child: Text(
                      'Enregistrez ou importez un audio puis lancez l\'analyse.',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 13))),
                  ]),
                ),

              const SizedBox(height: 24),

              // Bouton Analyser
              if (!_isAnalyzing)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF34A853), Color(0xFF4FC3F7)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Material(color: Colors.transparent,
                    child: InkWell(
                      onTap: _isRecording ? null : _runAnalysis,
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.analytics_outlined, color: Color(0xFFFFF8F0), size: 24),
                          SizedBox(width: 12),
                          Text('Analyser avec IA', style: TextStyle(color: Color(0xFFFFF8F0), fontSize: 16, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Color(0xFF34A853), strokeWidth: 2)),
                    SizedBox(width: 12),
                    Text('Analyse en cours...', style: TextStyle(color: Color(0xFF34A853), fontSize: 16, fontWeight: FontWeight.w600)),
                  ]),
                ),

              const SizedBox(height: 28),

              // Résultats
              if (_analysisDone) ...[
                DysarthriaResultCard(
                  niveau:      _niveau,
                  description: _description,
                  score:       (_score * 100).round(),
                  leger:       ((_toutesProbs['léger'] as num? ?? 0) * 100).round(),
                  modere:      ((_toutesProbs['modéré'] as num? ?? 0) * 100).round(),
                  severe:      ((_toutesProbs['sévère'] as num? ?? 0) * 100).round(),
                  labelBrut:   _labelBrut,
                ),
                const SizedBox(height: 16),

                // Bouton Sauvegarder
                if (!_sessionSaved)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF4FC3F7)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Material(color: Colors.transparent,
                      child: InkWell(
                        onTap: _isSaving ? null : _saveSession,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            if (_isSaving)
                              const SizedBox(width: 18, height: 18,
                                child: CircularProgressIndicator(color: Color(0xFF4FC3F7), strokeWidth: 2))
                            else
                              const Icon(Icons.save_outlined, color: Color(0xFF4FC3F7), size: 20),
                            const SizedBox(width: 8),
                            Text(_isSaving ? 'Sauvegarde...' : 'Sauvegarder la session',
                              style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 14, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF34A853).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.check_circle, color: Color(0xFF34A853), size: 20),
                      SizedBox(width: 8),
                      Text('Session sauvegardée', style: TextStyle(color: Color(0xFF34A853), fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
                  ),
              ],
            ],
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
      borderColor: isSelected ? const Color(0xFF34A853).withOpacity(0.35) : const Color(0xFFDCE7F0),
      child: Material(color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              Container(width: 52, height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: isStopCard
                      ? [const Color(0xFFE07B53), const Color(0xFFFF6B6B)]
                      : [const Color(0xFF34A853), const Color(0xFF4FC3F7)]),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFFFFF8F0), size: 26)),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center,
                style: TextStyle(
                  color: isStopCard ? const Color(0xFFE07B53) : const Color(0xFF2C3E50),
                  fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF34A853) : (isStopCard ? const Color(0xFFE07B53) : const Color(0xFF6B7280)),
                  fontSize: 11, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
            ]),
          ),
        ),
      ),
    );
  }
}