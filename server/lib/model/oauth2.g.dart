// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'oauth2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JWTAccessToken _$JWTAccessTokenFromJson(Map<String, dynamic> json) =>
    JWTAccessToken(
      audience: Uri.parse(json['aud'] as String),
      clientID: json['client_id'] as String,
      issuedAt: (json['iat'] as num).toInt(),
      issuer: Uri.parse(json['iss'] as String),
      jwtID: json['jti'] as String,
      expirationTime: (json['exp'] as num).toInt(),
      scope: json['scope'] as String,
      sub: json['sub'] as String,
    );

Map<String, dynamic> _$JWTAccessTokenToJson(JWTAccessToken instance) =>
    <String, dynamic>{
      'aud': instance.audience.toString(),
      'client_id': instance.clientID,
      'iat': instance.issuedAt,
      'iss': instance.issuer.toString(),
      'jti': instance.jwtID,
      'exp': instance.expirationTime,
      'scope': instance.scope,
      'sub': instance.sub,
    };
