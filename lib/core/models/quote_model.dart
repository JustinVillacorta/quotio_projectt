import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'template_model.dart';

part 'quote_model.g.dart';

enum QuoteStatus { draft, sent, viewed, approved, rejected, expired }

@JsonSerializable()
class ClientQuote extends Equatable {
  const ClientQuote({
    required this.id,
    required this.clientId,
    required this.templateId,
    required this.templateSnapshot,
    required this.selectedTier,
    required this.status,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.itemOverrides = const [],
    this.activityLog = const [],
    this.sentAt,
    this.viewedAt,
    this.approvedAt,
    this.rejectedAt,
    this.expiredAt,
    this.notes,
    this.themeId,
  });

  final String id;
  final String clientId;
  final String templateId;
  final TemplateSnapshot templateSnapshot;
  final PricingTier selectedTier;
  final QuoteStatus status;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ItemOverride> itemOverrides;
  final List<ActivityLogEntry> activityLog;
  final DateTime? sentAt;
  final DateTime? viewedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final DateTime? expiredAt;
  final String? notes;
  final String? themeId;

  factory ClientQuote.fromJson(Map<String, dynamic> json) =>
      _$ClientQuoteFromJson(json);

  Map<String, dynamic> toJson() => _$ClientQuoteToJson(this);

  ClientQuote copyWith({
    String? id,
    String? clientId,
    String? templateId,
    TemplateSnapshot? templateSnapshot,
    PricingTier? selectedTier,
    QuoteStatus? status,
    double? subtotal,
    double? discount,
    double? tax,
    double? total,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ItemOverride>? itemOverrides,
    List<ActivityLogEntry>? activityLog,
    DateTime? sentAt,
    DateTime? viewedAt,
    DateTime? approvedAt,
    DateTime? rejectedAt,
    DateTime? expiredAt,
    String? notes,
    String? themeId,
  }) {
    return ClientQuote(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      templateId: templateId ?? this.templateId,
      templateSnapshot: templateSnapshot ?? this.templateSnapshot,
      selectedTier: selectedTier ?? this.selectedTier,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      itemOverrides: itemOverrides ?? this.itemOverrides,
      activityLog: activityLog ?? this.activityLog,
      sentAt: sentAt ?? this.sentAt,
      viewedAt: viewedAt ?? this.viewedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      expiredAt: expiredAt ?? this.expiredAt,
      notes: notes ?? this.notes,
      themeId: themeId ?? this.themeId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        clientId,
        templateId,
        templateSnapshot,
        selectedTier,
        status,
        subtotal,
        discount,
        tax,
        total,
        createdBy,
        createdAt,
        updatedAt,
        itemOverrides,
        activityLog,
        sentAt,
        viewedAt,
        approvedAt,
        rejectedAt,
        expiredAt,
        notes,
        themeId,
      ];
}

@JsonSerializable()
class TemplateSnapshot extends Equatable {
  const TemplateSnapshot({
    required this.templateName,
    required this.templateVersion,
    required this.categoryGroupName,
    required this.items,
  });

  final String templateName;
  final int templateVersion;
  final String categoryGroupName;
  final List<TemplateItem> items;

  factory TemplateSnapshot.fromJson(Map<String, dynamic> json) =>
      _$TemplateSnapshotFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateSnapshotToJson(this);

  @override
  List<Object?> get props => [
        templateName,
        templateVersion,
        categoryGroupName,
        items,
      ];
}

@JsonSerializable()
class ItemOverride extends Equatable {
  const ItemOverride({
    required this.itemId,
    required this.isIncluded,
    this.customPrice,
  });

  final String itemId;
  final bool isIncluded;
  final double? customPrice;

  factory ItemOverride.fromJson(Map<String, dynamic> json) =>
      _$ItemOverrideFromJson(json);

  Map<String, dynamic> toJson() => _$ItemOverrideToJson(this);

  @override
  List<Object?> get props => [itemId, isIncluded, customPrice];
}

@JsonSerializable()
class ActivityLogEntry extends Equatable {
  const ActivityLogEntry({
    required this.id,
    required this.action,
    required this.userId,
    required this.userName,
    required this.timestamp,
    this.details,
  });

  final String id;
  final String action;
  final String userId;
  final String userName;
  final DateTime timestamp;
  final String? details;

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) =>
      _$ActivityLogEntryFromJson(json);

  Map<String, dynamic> toJson() => _$ActivityLogEntryToJson(this);

  @override
  List<Object?> get props => [id, action, userId, userName, timestamp, details];
}
