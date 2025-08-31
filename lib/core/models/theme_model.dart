import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'theme_model.g.dart';

@JsonSerializable()
class ThemeModel extends Equatable {
  const ThemeModel({
    required this.id,
    required this.name,
    required this.fontFamily,
    required this.fontScale,
    required this.primaryColor,
    required this.secondaryColor,
    required this.neutralColor,
    required this.logoPlacement,
    required this.headerStyle,
    required this.footerStyle,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String fontFamily;
  final double fontScale;
  final String primaryColor; // Hex color
  final String secondaryColor; // Hex color
  final String neutralColor; // Hex color
  final LogoPlacement logoPlacement;
  final HeaderStyle headerStyle;
  final FooterStyle footerStyle;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDefault;

  factory ThemeModel.fromJson(Map<String, dynamic> json) =>
      _$ThemeModelFromJson(json);

  Map<String, dynamic> toJson() => _$ThemeModelToJson(this);

  ThemeModel copyWith({
    String? id,
    String? name,
    String? fontFamily,
    double? fontScale,
    String? primaryColor,
    String? secondaryColor,
    String? neutralColor,
    LogoPlacement? logoPlacement,
    HeaderStyle? headerStyle,
    FooterStyle? footerStyle,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDefault,
  }) {
    return ThemeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fontFamily: fontFamily ?? this.fontFamily,
      fontScale: fontScale ?? this.fontScale,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      neutralColor: neutralColor ?? this.neutralColor,
      logoPlacement: logoPlacement ?? this.logoPlacement,
      headerStyle: headerStyle ?? this.headerStyle,
      footerStyle: footerStyle ?? this.footerStyle,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        fontFamily,
        fontScale,
        primaryColor,
        secondaryColor,
        neutralColor,
        logoPlacement,
        headerStyle,
        footerStyle,
        createdBy,
        createdAt,
        updatedAt,
        isDefault,
      ];
}

enum LogoPlacement { topLeft, topCenter, topRight }

@JsonSerializable()
class HeaderStyle extends Equatable {
  const HeaderStyle({
    required this.height,
    required this.backgroundColor,
    required this.textColor,
    this.borderWidth = 0,
    this.borderColor,
  });

  final double height;
  final String backgroundColor;
  final String textColor;
  final double borderWidth;
  final String? borderColor;

  factory HeaderStyle.fromJson(Map<String, dynamic> json) =>
      _$HeaderStyleFromJson(json);

  Map<String, dynamic> toJson() => _$HeaderStyleToJson(this);

  @override
  List<Object?> get props => [
        height,
        backgroundColor,
        textColor,
        borderWidth,
        borderColor,
      ];
}

@JsonSerializable()
class FooterStyle extends Equatable {
  const FooterStyle({
    required this.height,
    required this.backgroundColor,
    required this.textColor,
    this.borderWidth = 0,
    this.borderColor,
  });

  final double height;
  final String backgroundColor;
  final String textColor;
  final double borderWidth;
  final String? borderColor;

  factory FooterStyle.fromJson(Map<String, dynamic> json) =>
      _$FooterStyleFromJson(json);

  Map<String, dynamic> toJson() => _$FooterStyleToJson(this);

  @override
  List<Object?> get props => [
        height,
        backgroundColor,
        textColor,
        borderWidth,
        borderColor,
      ];
}
