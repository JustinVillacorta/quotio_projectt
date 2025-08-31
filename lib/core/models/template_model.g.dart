// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateModel _$TemplateModelFromJson(Map<String, dynamic> json) =>
    TemplateModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      categoryGroupId: json['categoryGroupId'] as String,
      version: (json['version'] as num).toInt(),
      isActive: json['isActive'] as bool,
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      themeId: json['themeId'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => TemplateItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TemplateModelToJson(TemplateModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'categoryGroupId': instance.categoryGroupId,
      'version': instance.version,
      'isActive': instance.isActive,
      'createdBy': instance.createdBy,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'themeId': instance.themeId,
      'items': instance.items,
    };

TemplateItem _$TemplateItemFromJson(Map<String, dynamic> json) => TemplateItem(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  tier1Price: (json['tier1Price'] as num).toDouble(),
  tier2Price: (json['tier2Price'] as num).toDouble(),
  tier3Price: (json['tier3Price'] as num).toDouble(),
  tier4Price: (json['tier4Price'] as num).toDouble(),
  tier1Included: json['tier1Included'] as bool,
  tier2Included: json['tier2Included'] as bool,
  tier3Included: json['tier3Included'] as bool,
  tier4Included: json['tier4Included'] as bool,
  sortOrder: (json['sortOrder'] as num).toInt(),
  unit: json['unit'] as String?,
);

Map<String, dynamic> _$TemplateItemToJson(TemplateItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'tier1Price': instance.tier1Price,
      'tier2Price': instance.tier2Price,
      'tier3Price': instance.tier3Price,
      'tier4Price': instance.tier4Price,
      'tier1Included': instance.tier1Included,
      'tier2Included': instance.tier2Included,
      'tier3Included': instance.tier3Included,
      'tier4Included': instance.tier4Included,
      'sortOrder': instance.sortOrder,
      'unit': instance.unit,
    };

CategoryGroup _$CategoryGroupFromJson(Map<String, dynamic> json) =>
    CategoryGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      sortOrder: (json['sortOrder'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$CategoryGroupToJson(CategoryGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'sortOrder': instance.sortOrder,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
