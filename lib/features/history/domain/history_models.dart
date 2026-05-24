import 'package:flutter/material.dart';

class HistoryStatModel {
  final String value;
  final String label;
  final IconData icon;
  const HistoryStatModel({required this.value, required this.label, required this.icon});
}

class HistorySessionModel {
  final String id;
  final String title;
  final String date;
  final String score;
  final String status;
  final String audioOriginalUrl;
  final String audioConvertedUrl;
  final String type;
  final DateTime createdAt;
  final double? severityScore;
  final String? niveauDetection;

  const HistorySessionModel({
    required this.id,
    required this.title,
    required this.date,
    required this.score,
    required this.status,
    required this.audioOriginalUrl,
    required this.audioConvertedUrl,
    required this.type,
    required this.createdAt,
    this.severityScore,
    this.niveauDetection,
  });

  factory HistorySessionModel.fromSupabase(Map<String, dynamic> data) {
    final type = data['type'] ?? 'conversion';

    // Supabase stocke en UTC → afficher directement sans conversion
    final raw = (data['created_at'] as String).trim();
    final createdAt = (DateTime.tryParse(raw.replaceFirst(' ', 'T')) ?? DateTime.now()).toUtc(); // rester en UTC pour affichage

    final day    = createdAt.day.toString().padLeft(2, '0');
    final month  = createdAt.month.toString().padLeft(2, '0');
    final year   = createdAt.year.toString();
    final hour   = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    final dateStr = '$day/$month/$year $hour:$minute';

    String title  = 'Session vocale';
    String status = 'Traitée';
    if (type == 'conversion') { title = 'Voix clarifiée'; status = 'Traitée'; }
    else if (type == 'detection') { title = 'Analyse dysarthrie'; status = data['niveau'] ?? 'Analysée'; }
    else if (type == 'tts') { title = 'Synthèse vocale'; status = 'Générée'; }
    else if (type == 'training') { title = 'Session entraînement'; status = 'Complétée'; }

    final score = data['score_confiance'] != null
        ? '${(data['score_confiance'] * 100).toStringAsFixed(0)} / 100'
        : data['severity_score'] != null
            ? '${data['severity_score'].toStringAsFixed(1)} / 7'
            : '--';

    return HistorySessionModel(
      id:                data['id'] ?? '',
      title:             title,
      date:              dateStr,
      score:             score,
      status:            status,
      audioOriginalUrl:  data['audio_original'] ?? data['audio_url'] ?? '',
      audioConvertedUrl: data['audio_converti'] ?? '',
      severityScore:     (data['severity_score'] as num?)?.toDouble(),
      niveauDetection:   data['niveau'] as String?,
      type:              type,
      createdAt:         createdAt,
    );
  }
}