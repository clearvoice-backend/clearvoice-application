import 'package:flutter/material.dart';

class UserProfileModel {
  final String fullName;
  final String email;
  final String avatarInitial;
  final String membershipLabel;

  const UserProfileModel({
    required this.fullName,
    required this.email,
    required this.avatarInitial,
    required this.membershipLabel,
  });
}

class ProfileStatModel {
  final String label;
  final String value;
  final IconData icon;

  const ProfileStatModel({
    required this.label,
    required this.value,
    required this.icon,
  });
}

class ProgressPointModel {
  final String week;
  final double score;

  const ProgressPointModel({required this.week, required this.score});
}

class ProfileMenuItemModel {
  final IconData icon;
  final String label;
  final String? badge;

  const ProfileMenuItemModel({
    required this.icon,
    required this.label,
    this.badge,
  });
}

class AchievementModel {
  final String emoji;
  final String title;

  const AchievementModel({required this.emoji, required this.title});
}
