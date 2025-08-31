// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientQuote _$ClientQuoteFromJson(Map<String, dynamic> json) => ClientQuote(
  id: json['id'] as String,
  clientId: json['clientId'] as String,
  templateId: json['templateId'] as String,
  templateSnapshot: TemplateSnapshot.fromJson(
    json['templateSnapshot'] as Map<String, dynamic>,
  ),
  selectedTier: $enumDecode(_$PricingTierEnumMap, json['selectedTier']),
  status: $enumDecode(_$QuoteStatusEnumMap, json['status']),
  subtotal: (json['subtotal'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  tax: (json['tax'] as num).toDouble(),
  total: (json['total'] as num).toDouble(),
  createdBy: json['createdBy'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  itemOverrides:
      (json['itemOverrides'] as List<dynamic>?)
          ?.map((e) => ItemOverride.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  activityLog:
      (json['activityLog'] as List<dynamic>?)
          ?.map((e) => ActivityLogEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  sentAt: json['sentAt'] == null
      ? null
      : DateTime.parse(json['sentAt'] as String),
  viewedAt: json['viewedAt'] == null
      ? null
      : DateTime.parse(json['viewedAt'] as String),
  approvedAt: json['approvedAt'] == null
      ? null
      : DateTime.parse(json['approvedAt'] as String),
  rejectedAt: json['rejectedAt'] == null
      ? null
      : DateTime.parse(json['rejectedAt'] as String),
  expiredAt: json['expiredAt'] == null
      ? null
      : DateTime.parse(json['expiredAt'] as String),
  notes: json['notes'] as String?,
  themeId: json['themeId'] as String?,
);

Map<String, dynamic> _$ClientQuoteToJson(ClientQuote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientId': instance.clientId,
      'templateId': instance.templateId,
      'templateSnapshot': instance.templateSnapshot,
      'selectedTier': _$PricingTierEnumMap[instance.selectedTier]!,
      'status': _$QuoteStatusEnumMap[instance.status]!,
      'subtotal': instance.subtotal,
      'discount': instance.discount,
      'tax': instance.tax,
      'total': instance.total,
      'createdBy': instance.createdBy,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'itemOverrides': instance.itemOverrides,
      'activityLog': instance.activityLog,
      'sentAt': instance.sentAt?.toIso8601String(),
      'viewedAt': instance.viewedAt?.toIso8601String(),
      'approvedAt': instance.approvedAt?.toIso8601String(),
      'rejectedAt': instance.rejectedAt?.toIso8601String(),
      'expiredAt': instance.expiredAt?.toIso8601String(),
      'notes': instance.notes,
      'themeId': instance.themeId,
    };

const _$PricingTierEnumMap = {
  PricingTier.tier1: 'tier1',
  PricingTier.tier2: 'tier2',
  PricingTier.tier3: 'tier3',
  PricingTier.tier4: 'tier4',
};

const _$QuoteStatusEnumMap = {
  QuoteStatus.draft: 'draft',
  QuoteStatus.sent: 'sent',
  QuoteStatus.viewed: 'viewed',
  QuoteStatus.approved: 'approved',
  QuoteStatus.rejected: 'rejected',
  QuoteStatus.expired: 'expired',
};

TemplateSnapshot _$TemplateSnapshotFromJson(Map<String, dynamic> json) =>
    TemplateSnapshot(
      templateName: json['templateName'] as String,
      templateVersion: (json['templateVersion'] as num).toInt(),
      categoryGroupName: json['categoryGroupName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => TemplateItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TemplateSnapshotToJson(TemplateSnapshot instance) =>
    <String, dynamic>{
      'templateName': instance.templateName,
      'templateVersion': instance.templateVersion,
      'categoryGroupName': instance.categoryGroupName,
      'items': instance.items,
    };

ItemOverride _$ItemOverrideFromJson(Map<String, dynamic> json) => ItemOverride(
  itemId: json['itemId'] as String,
  isIncluded: json['isIncluded'] as bool,
  customPrice: (json['customPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ItemOverrideToJson(ItemOverride instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'isIncluded': instance.isIncluded,
      'customPrice': instance.customPrice,
    };

ActivityLogEntry _$ActivityLogEntryFromJson(Map<String, dynamic> json) =>
    ActivityLogEntry(
      id: json['id'] as String,
      action: json['action'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      details: json['details'] as String?,
    );

Map<String, dynamic> _$ActivityLogEntryToJson(ActivityLogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'action': instance.action,
      'userId': instance.userId,
      'userName': instance.userName,
      'timestamp': instance.timestamp.toIso8601String(),
      'details': instance.details,
    };
