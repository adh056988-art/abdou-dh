import 'package:flutter/material.dart';

/// أدوار المستخدم داخل العشيرة.
enum MemberRole { member, elder, admin }

extension MemberRoleLabel on MemberRole {
  String get label {
    switch (this) {
      case MemberRole.member:
        return 'عضو عشيرة';
      case MemberRole.elder:
        return 'شيخ / عيّان';
      case MemberRole.admin:
        return 'مشرف التطبيق';
    }
  }

  static MemberRole fromName(String? name) {
    switch (name) {
      case 'elder':
        return MemberRole.elder;
      case 'admin':
        return MemberRole.admin;
      default:
        return MemberRole.member;
    }
  }
}

class MemberProfile {
  const MemberProfile({
    required this.name,
    required this.branch,
    required this.phone,
    required this.role,
  });

  final String name;
  final String branch;
  final String phone;
  final MemberRole role;

  Map<String, dynamic> toJson() => {
        'name': name,
        'branch': branch,
        'phone': phone,
        'role': role.name,
      };

  factory MemberProfile.fromJson(Map<String, dynamic> json) => MemberProfile(
        name: (json['name'] ?? '') as String,
        branch: (json['branch'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        role: MemberRoleLabel.fromName(json['role'] as String?),
      );
}

/// معلم من معالم تجنينت على الخريطة التفاعلية.
class Landmark {
  const Landmark({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.narration,
    required this.dx,
    required this.dy,
    required this.icon,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String narration;

  /// الموضع على الخريطة كنسبة من العرض (0 إلى 1).
  final double dx;

  /// الموضع على الخريطة كنسبة من الارتفاع (0 إلى 1).
  final double dy;
  final IconData icon;
}

class ClanProgram {
  const ClanProgram({
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    this.isAnnouncement = false,
  });

  final String title;
  final String description;
  final String category;
  final IconData icon;
  final bool isAnnouncement;
}

class NewsItem {
  const NewsItem({
    required this.title,
    required this.summary,
    required this.date,
  });

  final String title;
  final String summary;
  final String date;
}

class FamilyBranch {
  const FamilyBranch({
    required this.name,
    required this.description,
    required this.families,
  });

  final String name;
  final String description;
  final List<String> families;
}

class HeritageItem {
  const HeritageItem({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

class Elder {
  const Elder({
    required this.name,
    required this.role,
    required this.note,
  });

  final String name;
  final String role;
  final String note;
}
