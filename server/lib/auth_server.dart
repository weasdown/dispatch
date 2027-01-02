import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as sio;
import 'package:shelf_router/shelf_router.dart';

import 'middleware/logger.dart';

part 'auth_server.g.dart';

final class AuthServer {
  AuthServer({required this.port});

  static Uri get defaultAudience =>
      Uri.parse('https://${InternetAddress.loopbackIPv4.host}:1234');

  static int get defaultPort => 4321;

  final String host = 'localhost';

  late final Logger log = Logger(runtimeType.toString());

  static FutureOr<Response> _notFoundHandler(Request request) =>
      Response.notFound('Endpoint ${request.url.path} not found');

  final int port;

  Future<void> serve() async {
    // For running in containers, we respect the PORT environment variable.
    log.info('Starting auth server...');

    // Use any available host or container IP (usually `0.0.0.0`).
    final ip = InternetAddress.anyIPv4;

    final handler = Pipeline()
        .addMiddleware(logRequests(logger: logger(log)))
        .addHandler(Router(notFoundHandler: _notFoundHandler).call);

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

// // Copied from https://github.com/jonasroussel/dart_jsonwebtoken/blob/main/example/example.dart
// void main() {
//   // print('----- HMAC SHA-256 ------');
//   // hs256();
//   // print('-------------------------\n');
//
//   print('----- RSA SHA-256 -----');
//   rs256();
//   print('-----------------------\n');
//
//   // print('----- ECDSA P-256 -----');
//   // es256();
//   // print('-----------------------\n');
//   //
//   // print('----- ECDSA secp256k -----');
//   // es256k();
//   // print('--------------------------\n');
//   //
//   // print('----- RSA-PSS SHA-256 -----');
//   // ps256();
//   // print('---------------------------\n');
//   //
//   // print('----- RSA Certificate -----');
//   // rsaCert();
//   // print('---------------------------\n');
//   //
//   // print('----- EdDSA -----');
//   // eddsa();
//   // print('-----------------\n');
// }
//
// // // HMAC SHA-256 algorithm
// // void hs256() {
// //   String token;
// //
// //   /* Sign */
// //   {
// //     // Create a json web token
// //     final jwt = JWT({
// //       'id': 123,
// //       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
// //     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
// //
// //     // Sign it
// //     token = jwt.sign(SecretKey('secret passphrase'));
// //
// //     print('Signed token: $token\n');
// //   }
// //
// //   /* Verify */
// //   {
// //     try {
// //       // Verify a token
// //       final jwt = JWT.verify(token, SecretKey('secret passphrase'));
// //
// //       print('Payload: ${jwt.payload}');
// //     } on JWTExpiredException {
// //       print('jwt expired');
// //     } on JWTException catch (ex) {
// //       print(ex.message); // ex: invalid signature
// //     }
// //   }
// // }
//
// // RSA SHA-256 algorithm
// void rs256() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: _JWTBuilder.issuer.toString());
//
//     print('cwd: ${Directory.current}');
//
//     // Sign it
//     final pem = File('${Constants.credentialsPath}/server.csr')
//         .readAsStringSync();
//     final key = RSAPrivateKey(pem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.RS256);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('${Constants.credentialsPath}/server.key')
//           .readAsStringSync();
//       final key = RSAPublicKey(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }

// // ECDSA P-256 algorithm
// void es256() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
//
//     // Sign it
//     final pem = File('./example/ec_private.pem').readAsStringSync();
//     final key = ECPrivateKey(pem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.ES256);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('./example/ec_public.pem').readAsStringSync();
//       final key = ECPublicKey(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }
//
// // ECDSA secp256k algorithm
// void es256k() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
//
//     // Sign it
//     final pem = File('./example/ec_256k_private.pem').readAsStringSync();
//     final key = ECPrivateKey(pem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.ES256K);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('./example/ec_256k_public.pem').readAsStringSync();
//       final key = ECPublicKey(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }
//
// // RSA-PSS SHA-256 algorithm
// void ps256() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
//
//     // Sign it
//     final pem = File('./example/rsa_pss_private.pem').readAsStringSync();
//     final key = RSAPrivateKey(pem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.PS256);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('./example/rsa_pss_public.pem').readAsStringSync();
//       final key = RSAPublicKey(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }
//
// // RSA Certificate
// void rsaCert() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
//
//     // Sign it
//     final pem = File('./example/rsa_cert_private.pem').readAsStringSync();
//     final key = RSAPrivateKey(pem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.RS256);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('./example/rsa_certificate.pem').readAsStringSync();
//       final key = RSAPublicKey.cert(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }
//
// void eddsa() {
//   String token;
//
//   /* Sign */
//   {
//     // Create a json web token
//     final jwt = JWT({
//       'id': 123,
//       'server': {'id': '3e4fc296', 'loc': 'euw-2'},
//     }, issuer: 'https://github.com/jonasroussel/dart_jsonwebtoken');
//
//     // Sign it
//     final privPem = File('./example/eddsa_private.pem').readAsStringSync();
//     final key = EdDSAPrivateKey.fromPEM(privPem);
//
//     token = jwt.sign(key, algorithm: JWTAlgorithm.EdDSA);
//
//     print('Signed token: $token\n');
//   }
//
//   /* Verify */
//   {
//     try {
//       // Verify a token
//       final pem = File('./example/eddsa_public.pem').readAsStringSync();
//       final key = EdDSAPublicKey.fromPEM(pem);
//
//       final jwt = JWT.verify(token, key);
//
//       print('Payload: ${jwt.payload}');
//     } on JWTExpiredException {
//       print('jwt expired');
//     } on JWTException catch (ex) {
//       print(ex.message); // ex: invalid signature
//     }
//   }
// }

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
