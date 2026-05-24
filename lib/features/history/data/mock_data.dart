import 'package:flutter/material.dart';
import '../domain/history_models.dart';

const mockHistoryStats = [
  HistoryStatModel(value: '24', label: 'Sessions', icon: Icons.library_music_rounded),
  HistoryStatModel(value: '+14%', label: 'Progression', icon: Icons.trending_up_rounded),
  HistoryStatModel(value: '42', label: 'Score moyen', icon: Icons.analytics_rounded),
];

const mockHistorySessions = [
  HistorySessionModel(
    title: 'Voix clarifiée',
    audio: 'voix_enregistree_1778648969183.wav',
    date: 'Aujourd’hui 14:30',
    score: '42 / 100',
    status: 'Traitée',
  ),
  HistorySessionModel(
    title: 'Conversion régénérée',
    audio: 'audio_importe_patient.wav',
    date: 'Aujourd’hui 10:15',
    score: '38 / 100',
    status: 'Régénérée',
  ),
  HistorySessionModel(
    title: 'Voix partagée',
    audio: 'phrase_test_m4a.m4a',
    date: 'Hier 16:20',
    score: '45 / 100',
    status: 'Partagée',
  ),
  HistorySessionModel(
    title: 'Session vocale',
    audio: 'exercice_clarte.wav',
    date: 'Lundi 09:40',
    score: '51 / 100',
    status: 'Sauvegardée',
  ),
];
