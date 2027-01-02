// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_error_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthErrorResponse _$AuthErrorResponseFromJson(Map<String, dynamic> json) =>
    AuthErrorResponse(
      statusCode:
          (json['status_code'] as num?)?.toInt() ?? HttpStatus.badRequest,
      error: ErrorParameter.fromJson(json['error'] as String),
      errorDescription: json['error_description'] as String?,
      errorUri: json['error_uri'] as String?,
    );

Map<String, dynamic> _$AuthErrorResponseToJson(AuthErrorResponse instance) =>
    <String, dynamic>{
      'error': instance.error,
      'error_description': instance.errorDescription,
      'error_uri': instance.errorUri,
      'status_code': instance.statusCode,
    };
