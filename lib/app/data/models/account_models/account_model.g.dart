// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountModel _$AccountModelFromJson(Map<String, dynamic> json) => AccountModel(
  uid: json['id'] as String,
  email: json['email'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  type: $enumDecode(_$AccountTypeEnumMap, json['type']),
  provider: $enumDecode(_$AuthProviderEnumMap, json['provider']),
);

Map<String, dynamic> _$AccountModelToJson(AccountModel instance) =>
    <String, dynamic>{
      'id': instance.uid,
      'email': instance.email,
      'createdAt': instance.createdAt.toIso8601String(),
      'type': _$AccountTypeEnumMap[instance.type]!,
      'provider': _$AuthProviderEnumMap[instance.provider]!,
    };

const _$AccountTypeEnumMap = {
  AccountType.guest: 'guest',
  AccountType.normal: 'normal',
  AccountType.business: 'business',
};

const _$AuthProviderEnumMap = {
  AuthProvider.email: 'email',
  AuthProvider.google: 'google',
};
