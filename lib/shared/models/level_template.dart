import 'package:equatable/equatable.dart';

class LevelTemplate extends Equatable {
  const LevelTemplate({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String? description;
  final int sortOrder;
  final bool isActive;

  String titleFor(String locale) => locale.startsWith('ar') ? titleAr : titleEn;

  factory LevelTemplate.fromJson(Map<String, dynamic> json) {
    return LevelTemplate(
      id: json['id'] as String,
      titleAr: json['title_ar'] as String,
      titleEn: json['title_en'] as String,
      description: json['description'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [id, titleAr, titleEn, description, sortOrder, isActive];
}
