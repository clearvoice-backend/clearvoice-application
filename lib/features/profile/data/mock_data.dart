import 'package:flutter/material.dart';
import '../domain/profile_models.dart';

const mockUserProfile = UserProfileModel(
  fullName: 'Marie Dupont',
  email: 'marie.dupont@email.com',
  avatarInitial: 'M',
  membershipLabel: 'Membre Premium',
);

const mockProfileStats = [
  ProfileStatModel(label: 'Jours actifs', value: '24', icon: Icons.calendar_today),
  ProfileStatModel(label: 'Série actuelle', value: '7', icon: Icons.local_fire_department),
  ProfileStatModel(label: 'Médailles', value: '12', icon: Icons.emoji_events),
];

const mockProgressData = [
  ProgressPointModel(week: 'S1', score: 0.58),
  ProgressPointModel(week: 'S2', score: 0.62),
  ProgressPointModel(week: 'S3', score: 0.67),
  ProgressPointModel(week: 'S4', score: 0.72),
];

const mockProfileMenuItems = [
  ProfileMenuItemModel(icon: Icons.settings, label: 'Paramètres'),
  ProfileMenuItemModel(icon: Icons.notifications, label: 'Notifications', badge: '3'),
  ProfileMenuItemModel(icon: Icons.emoji_events, label: 'Mes récompenses'),
  ProfileMenuItemModel(icon: Icons.bar_chart, label: 'Statistiques détaillées'),
  ProfileMenuItemModel(icon: Icons.help_outline, label: 'Aide & Support'),
];

const mockAchievements = [
  AchievementModel(emoji: '🎯', title: 'Première semaine'),
  AchievementModel(emoji: '🔥', title: 'Série de 7 jours'),
  AchievementModel(emoji: '💪', title: '50 exercices'),
  AchievementModel(emoji: '⭐', title: 'Progression parfaite'),
];
