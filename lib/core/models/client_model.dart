import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_model.g.dart';

@JsonSerializable()
class ClientModel extends Equatable {
  const ClientModel({
    required this.id,
    required this.companyName,
    required this.contactName,
    required this.email,
    required this.phone,
    required this.address,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.additionalEmails = const [],
  });

  final String id;
  final String companyName;
  final String contactName;
  final String email;
  final String phone;
  final Address address;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> additionalEmails;

  factory ClientModel.fromJson(Map<String, dynamic> json) =>
      _$ClientModelFromJson(json);

  Map<String, dynamic> toJson() => _$ClientModelToJson(this);

  ClientModel copyWith({
    String? id,
    String? companyName,
    String? contactName,
    String? email,
    String? phone,
    Address? address,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? additionalEmails,
  }) {
    return ClientModel(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      contactName: contactName ?? this.contactName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      additionalEmails: additionalEmails ?? this.additionalEmails,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyName,
        contactName,
        email,
        phone,
        address,
        createdBy,
        createdAt,
        updatedAt,
        additionalEmails,
      ];
}

@JsonSerializable()
class Address extends Equatable {
  const Address({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  Address copyWith({
    String? street,
    String? city,
    String? state,
    String? zipCode,
    String? country,
  }) {
    return Address(
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
    );
  }

  @override
  List<Object?> get props => [street, city, state, zipCode, country];
}
