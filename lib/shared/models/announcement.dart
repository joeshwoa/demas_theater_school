import 'package:equatable/equatable.dart';

import 'enums.dart';

class Announcement extends Equatable {
  const Announcement({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    this.waveId,
    this.priority = AnnouncementPriority.normal,
    required this.publishedAt,
    this.expiresAt,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String? waveId;
  final AnnouncementPriority priority;
  final DateTime publishedAt;
  final DateTime? expiresAt;

  String titleFor(String locale) => locale.startsWith('ar') ? titleAr : titleEn;
  String bodyFor(String locale) => locale.startsWith('ar') ? bodyAr : bodyEn;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      titleAr: json['title_ar'] as String,
      titleEn: json['title_en'] as String,
      bodyAr: json['body_ar'] as String,
      bodyEn: json['body_en'] as String,
      waveId: json['wave_id'] as String?,
      priority: AnnouncementPriority.fromString(
        json['priority'] as String? ?? 'normal',
      ),
      publishedAt: DateTime.parse(json['published_at'] as String),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        titleAr,
        titleEn,
        bodyAr,
        bodyEn,
        waveId,
        priority,
        publishedAt,
        expiresAt,
      ];
}
