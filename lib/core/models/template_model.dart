import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_model.g.dart';

enum PricingTier { tier1, tier2, tier3, tier4 }

@JsonSerializable()
class TemplateModel extends Equatable {
  const TemplateModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryGroupId,
    required this.version,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.themeId,
    this.items = const [],
  });

  final String id;
  final String name;
  final String description;
  final String categoryGroupId;
  final int version;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? themeId;
  final List<TemplateItem> items;

  factory TemplateModel.fromJson(Map<String, dynamic> json) =>
      _$TemplateModelFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateModelToJson(this);

  TemplateModel copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryGroupId,
    int? version,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? themeId,
    List<TemplateItem>? items,
  }) {
    return TemplateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryGroupId: categoryGroupId ?? this.categoryGroupId,
      version: version ?? this.version,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      themeId: themeId ?? this.themeId,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        categoryGroupId,
        version,
        isActive,
        createdBy,
        createdAt,
        updatedAt,
        themeId,
        items,
      ];
}

@JsonSerializable()
class TemplateItem extends Equatable {
  const TemplateItem({
    required this.id,
    required this.name,
    required this.description,
    required this.tier1Price,
    required this.tier2Price,
    required this.tier3Price,
    required this.tier4Price,
    required this.tier1Included,
    required this.tier2Included,
    required this.tier3Included,
    required this.tier4Included,
    required this.sortOrder,
    this.unit,
  });

  final String id;
  final String name;
  final String description;
  final double tier1Price;
  final double tier2Price;
  final double tier3Price;
  final double tier4Price;
  final bool tier1Included;
  final bool tier2Included;
  final bool tier3Included;
  final bool tier4Included;
  final int sortOrder;
  final String? unit;

  factory TemplateItem.fromJson(Map<String, dynamic> json) =>
      _$TemplateItemFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateItemToJson(this);

  double getPriceForTier(PricingTier tier) {
    switch (tier) {
      case PricingTier.tier1:
        return tier1Price;
      case PricingTier.tier2:
        return tier2Price;
      case PricingTier.tier3:
        return tier3Price;
      case PricingTier.tier4:
        return tier4Price;
    }
  }

  bool isIncludedInTier(PricingTier tier) {
    switch (tier) {
      case PricingTier.tier1:
        return tier1Included;
      case PricingTier.tier2:
        return tier2Included;
      case PricingTier.tier3:
        return tier3Included;
      case PricingTier.tier4:
        return tier4Included;
    }
  }

  TemplateItem copyWith({
    String? id,
    String? name,
    String? description,
    double? tier1Price,
    double? tier2Price,
    double? tier3Price,
    double? tier4Price,
    bool? tier1Included,
    bool? tier2Included,
    bool? tier3Included,
    bool? tier4Included,
    int? sortOrder,
    String? unit,
  }) {
    return TemplateItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tier1Price: tier1Price ?? this.tier1Price,
      tier2Price: tier2Price ?? this.tier2Price,
      tier3Price: tier3Price ?? this.tier3Price,
      tier4Price: tier4Price ?? this.tier4Price,
      tier1Included: tier1Included ?? this.tier1Included,
      tier2Included: tier2Included ?? this.tier2Included,
      tier3Included: tier3Included ?? this.tier3Included,
      tier4Included: tier4Included ?? this.tier4Included,
      sortOrder: sortOrder ?? this.sortOrder,
      unit: unit ?? this.unit,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        tier1Price,
        tier2Price,
        tier3Price,
        tier4Price,
        tier1Included,
        tier2Included,
        tier3Included,
        tier4Included,
        sortOrder,
        unit,
      ];
}

@JsonSerializable()
class CategoryGroup extends Equatable {
  const CategoryGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CategoryGroup.fromJson(Map<String, dynamic> json) =>
      _$CategoryGroupFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryGroupToJson(this);

  CategoryGroup copyWith({
    String? id,
    String? name,
    String? description,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        sortOrder,
        createdAt,
        updatedAt,
      ];
}
