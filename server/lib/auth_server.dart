import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as sio;
import 'package:shelf_router/shelf_router.dart';

import 'middleware/logger.dart';
import 'routes/login.dart';

part 'auth_server.g.dart';

final class AuthServer {
  AuthServer({required this.port}) {
    log = Logger(runtimeType.toString());
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
  }

  static Uri get defaultAudience =>
      Uri.parse('https://${InternetAddress.loopbackIPv4.host}:1234');

  static int get defaultPort => 4321;

  final String host = 'localhost';

  late final Logger log;

  static FutureOr<Response> _notFoundHandler(Request request) =>
      Response.notFound('Endpoint ${request.url.path} not found');

  final int port;

  Future<void> serve() async {
    // For running in containers, we respect the PORT environment variable.
    log.info('Starting auth server...');

    // Use any available host or container IP (usually `0.0.0.0`).
    final ip = InternetAddress.anyIPv4;

    // Configure routes.
    final router = Router(notFoundHandler: _notFoundHandler)
      ..mount('/login', LoginApi().router.call);

    final handler = Pipeline()
        .addMiddleware(logRequests(logger: logger(log)))
        .addHandler(router.call);

    // For running in containers, we respect the PORT environment variable.
    log.info('Starting auth server...');

    log.finer('Using port $port for auth server');
    final server = await sio.serve(handler, ip, port);
    log.info(
      'Auth server listening ${ip == InternetAddress.anyIPv4 ? 'for any IPv4 address ' : ''}on port ${server.port}',
    );
  }

  String get tokenEndpoint => '/token';
}

extension StringBase64Encode on String {
  // String encodeAsBase64() => base64.encode(utf8.encode(this));

  String encodeAsBase64URL() => base64Url.encode(utf8.encode(this));
}

extension MapBase64Encode on Map<String, Object?> {
  // String encodeAsBase64() => json.encode(this).encodeAsBase64();

  String encodeAsBase64URL() => json.encode(this).encodeAsBase64URL();
}

/// See https://www.oauth.com/oauth2-servers/access-tokens/access-token-response/.
@JsonSerializable(includeIfNull: false)
final class AccessTokenResponse {
  const AccessTokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.refreshToken,
    this.scope,
  });

  @JsonKey(name: 'access_token')
  final String accessToken;

  @JsonKey(name: 'expires_in')
  final int expiresIn;

  @JsonKey(name: 'refresh_token')
  final String? refreshToken;

  @JsonKey(name: 'scope')
  final String? scope;

  // TODO convert to enum
  @JsonKey(name: 'token_type')
  final String tokenType;

  factory AccessTokenResponse.fromJson(Map<String, dynamic> json) =>
      _$AccessTokenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AccessTokenResponseToJson(this);
}

/// See https://www.oauth.com/oauth2-servers/access-tokens/access-token-response/#:~:text=Unsuccessful%20Response.
@JsonSerializable()
final class AuthErrorResponse {
  AuthErrorResponse({
    this.statusCode = HttpStatus.badRequest,
    required this.error,
    this.errorDescription,
    this.errorUri,
  });

  final ErrorParameter error;

  @JsonKey(name: 'error_description')
  final String? errorDescription;

  @JsonKey(name: 'error_uri')
  final String? errorUri;

  @JsonKey(name: 'status_code')
  final int statusCode;

  factory AuthErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthErrorResponseFromJson(json);

  Map<String, Object?> toJson() => _$AuthErrorResponseToJson(this);
}

/// For use in an [AuthErrorResponse].
enum ErrorParameter {
  invalidRequest,
  invalidClient,
  invalidGrant,
  invalidScope,
  unauthorizedClient,
  unsupportedGrantType;

  factory ErrorParameter.fromJson(String value) => switch (value) {
    'invalid_request' => invalidRequest,
    'invalid_client' => invalidClient,
    'invalid_grant' => invalidGrant,
    'invalid_scope' => invalidScope,
    'unauthorized_client' => unauthorizedClient,
    'unsupported_grant_type' => unsupportedGrantType,
    _ => throw ArgumentError.value(
      value,
      'value',
      'invalid error parameter value. Must be one of: ${ErrorParameter.values}',
    ),
  };

  String toJson() => switch (this) {
    ErrorParameter.invalidRequest => 'invalid_request',
    ErrorParameter.invalidClient => 'invalid_client',
    ErrorParameter.invalidGrant => 'invalid_grant',
    ErrorParameter.invalidScope => 'invalid_scope',
    ErrorParameter.unauthorizedClient => 'unauthorized_client',
    ErrorParameter.unsupportedGrantType => 'unsupported_grant_type',
  };
}
