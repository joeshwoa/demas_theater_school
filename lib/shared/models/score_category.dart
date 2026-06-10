import 'package:equatable/equatable.dart';

class ScoreCategory extends Equatable {
  const ScoreCategory({
    required this.id,
    this.waveId,
    this.baseCategoryId,
    required this.nameAr,
    required this.nameEn,
    required this.maxScore,
    required this.weight,
    this.sortOrder = 0,
    this.isAttendance = false,
    this.isActive = true,
  });

  final String id;
  final String? waveId;
  final String? baseCategoryId;
  final String nameAr;
  final String nameEn;
  final double maxScore;
  final double weight;
  final int sortOrder;
  final bool isAttendance;
  final bool isActive;

  bool get isGlobal => waveId == null && baseCategoryId == null;
  bool get isWaveOverride => waveId != null && baseCategoryId != null;

  String nameFor(String locale) =>
      locale.startsWith('ar') ? nameAr : nameEn;

  factory ScoreCategory.fromJson(Map<String, dynamic> json) {
    return ScoreCategory(
      id: json['id'] as String,
      waveId: json['wave_id'] as String?,
      baseCategoryId: json['base_category_id'] as String?,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      maxScore: (json['max_score'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      sortOrder: json['sort_order'] as int? ?? 0,
      isAttendance: json['is_attendance'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'name_ar': nameAr,
        'name_en': nameEn,
        'max_score': maxScore,
        'weight': weight,
        'sort_order': sortOrder,
        'is_active': isActive,
        if (waveId != null) 'wave_id': waveId,
        if (baseCategoryId != null) 'base_category_id': baseCategoryId,
      };

  @override
  List<Object?> get props => [
        id,
        waveId,
        baseCategoryId,
        nameAr,
        nameEn,
        maxScore,
        weight,
        sortOrder,
        isAttendance,
        isActive,
      ];
}
