// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ThemeModel _$ThemeModelFromJson(Map<String, dynamic> json) => ThemeModel(
  id: json['id'] as String,
  name: json['name'] as String,
  fontFamily: json['fontFamily'] as String,
  fontScale: (json['fontScale'] as num).toDouble(),
  primaryColor: json['primaryColor'] as String,
  secondaryColor: json['secondaryColor'] as String,
  neutralColor: json['neutralColor'] as String,
  logoPlacement: $enumDecode(_$LogoPlacementEnumMap, json['logoPlacement']),
  headerStyle: HeaderStyle.fromJson(
    json['headerStyle'] as Map<String, dynamic>,
  ),
  footerStyle: FooterStyle.fromJson(
    json['footerStyle'] as Map<String, dynamic>,
  ),
  createdBy: json['createdBy'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  isDefault: json['isDefault'] as bool? ?? false,
);

Map<String, dynamic> _$ThemeModelToJson(ThemeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'fontFamily': instance.fontFamily,
      'fontScale': instance.fontScale,
      'primaryColor': instance.primaryColor,
      'secondaryColor': instance.secondaryColor,
      'neutralColor': instance.neutralColor,
      'logoPlacement': _$LogoPlacementEnumMap[instance.logoPlacement]!,
      'headerStyle': instance.headerStyle,
      'footerStyle': instance.footerStyle,
      'createdBy': instance.createdBy,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isDefault': instance.isDefault,
    };

const _$LogoPlacementEnumMap = {
  LogoPlacement.topLeft: 'topLeft',
  LogoPlacement.topCenter: 'topCenter',
  LogoPlacement.topRight: 'topRight',
};

HeaderStyle _$HeaderStyleFromJson(Map<String, dynamic> json) => HeaderStyle(
  height: (json['height'] as num).toDouble(),
  backgroundColor: json['backgroundColor'] as String,
  textColor: json['textColor'] as String,
  borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 0,
  borderColor: json['borderColor'] as String?,
);

Map<String, dynamic> _$HeaderStyleToJson(HeaderStyle instance) =>
    <String, dynamic>{
      'height': instance.height,
      'backgroundColor': instance.backgroundColor,
      'textColor': instance.textColor,
      'borderWidth': instance.borderWidth,
      'borderColor': instance.borderColor,
    };

FooterStyle _$FooterStyleFromJson(Map<String, dynamic> json) => FooterStyle(
  height: (json['height'] as num).toDouble(),
  backgroundColor: json['backgroundColor'] as String,
  textColor: json['textColor'] as String,
  borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 0,
  borderColor: json['borderColor'] as String?,
);

Map<String, dynamic> _$FooterStyleToJson(FooterStyle instance) =>
    <String, dynamic>{
      'height': instance.height,
      'backgroundColor': instance.backgroundColor,
      'textColor': instance.textColor,
      'borderWidth': instance.borderWidth,
      'borderColor': instance.borderColor,
    };
