import 'package:equatable/equatable.dart';

import 'enums.dart';

class MaterialBlock extends Equatable {
  const MaterialBlock({
    required this.id,
    required this.lessonTemplateId,
    required this.sortOrder,
    required this.blockType,
    required this.payload,
  });

  final String id;
  final String lessonTemplateId;
  final int sortOrder;
  final MaterialBlockType blockType;
  final Map<String, dynamic> payload;

  String? get url => payload['url'] as String?;
  String? get caption => payload['caption'] as String?;
  String? get title => payload['title'] as String?;
  List<dynamic>? get delta => payload['delta'] as List<dynamic>?;
  List<dynamic>? get blocks => payload['blocks'] as List<dynamic>?;

  factory MaterialBlock.fromJson(Map<String, dynamic> json) {
    return MaterialBlock(
      id: json['id'] as String,
      lessonTemplateId: json['lesson_template_id'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
      blockType: MaterialBlockType.fromString(json['block_type'] as String),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  @override
  List<Object?> get props => [id, lessonTemplateId, sortOrder, blockType, payload];
}
