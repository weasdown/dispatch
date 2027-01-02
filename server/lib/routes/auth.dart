import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shelf/shelf.dart';

import '../auth_server.dart';
import '../config/constants.dart';
import '../model/json_response.dart';
import '../model/login/login.dart';
import '../model/oauth2.dart';
import 'api.dart';

class AuthApi extends Api {
  AuthApi({required this.audience});

  final Uri audience;

  /// Builds a [JSON Web Signature (JWS)](https://www.rfc-editor.org/info/rfc7515/)
  /// that contains a [JSON Web Token (JWT)](https://www.jwt.io/). The JWT
  /// authorises the client to perform particular operations on the main dispatch server.
  JsonResponse _buildBearerToken(String clientID, Uri audience) {
    final jwtWithExpiry = _JWTBuilder().build(clientID, audience);

    final jwt = jwtWithExpiry.jwt;
    final signedJWT = _signJWT(jwt);

    final accessTokenResponse = AccessTokenResponse(
      accessToken: 'Bearer $signedJWT',
      expiresIn: jwtWithExpiry.expiryDuration,
      tokenType: 'Bearer',
    );

    return JsonResponse.ok(accessTokenResponse);
  }

  @override
  List<Endpoint> get endpoints {
    // Get authorization.
    final authorization = Endpoint(HttpMethod.get, '$rootPath/authorization', (
      Request request,
    ) {
      log.info('In /authorization endpoint');
      return JsonResponse.notImplemented(
        'Authorization endpoint is not yet implemented.',
      );
    });

    // Get a bearer token.
    final token = Endpoint(HttpMethod.get, '$rootPath/token', (
      Request request,
    ) {
      log.info('In /token endpoint');
      final queryParams = request.url.queryParameters;

      final validatedCredentials = _validateQueryParameters(queryParams);
      return validatedCredentials.jsonResponse ??
          _buildBearerToken(validatedCredentials.clientID!, audience);
    });

    return [authorization, token];
  }

  final String rootPath = '/oauth2';

  static final String _secretKey =
      'ZGlzcGF0Y2gtYXV0aC1zZXJ2ZXItc2VjcmV0LWtleQ==';

  /// Cryptographically signs a JSON Web Token.
  ///
  /// Produces a string of the base64-encoded, signed value, e.g.
  /// `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJjbGllbnRfaWQiLCJhZG1pbiI6dHJ1ZSwiaWF0IjoxNzk0OTAzMjY4LCJpc3MiOiJodHRwczovL2dpdGh1Yi5jb20vd2Vhc2Rvd24vZGlzcGF0Y2gvc2VydmVyIn0.DE8TJ4494LhfIvN-YUglgZO-j_rchso2lTicNDXHGfw`.
  String _signJWT(JWT jwt) => jwt.sign(
    SecretKey(_secretKey, isBase64Encoded: true),
    algorithm: JWTAlgorithm.HS256,
  );

  ValidatedClientCredentials _validateQueryParameters(
    Map<String, String> queryParams,
  ) {
    // Must have grant_type query parameter.
    final grantTypeValue = queryParams['grant_type'];
    if (grantTypeValue == null || grantTypeValue.isEmpty) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.badRequest(
          'Query parameters must contain grant_type.',
        ),
      );
    }
    // grant_type must be one of the supported values.
    if (!_SupportedGrantType.isSupported(grantTypeValue)) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.notImplemented(
          'Grant type $grantTypeValue is not yet implemented. Must be one of: '
          '${_SupportedGrantType._names}',
        ),
      );
    }

    // Must have a client_id query parameter.
    final clientIDValue = queryParams['client_id'];
    final clientSecretValue = queryParams['client_secret'];
    if (clientIDValue == null || clientIDValue.isEmpty) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.badRequest(
          'Query parameters must contain client_id.',
        ),
      );
    }

    // Must have a client_secret query parameter.
    if (clientSecretValue == null || clientSecretValue.isEmpty) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.badRequest(
          'Query parameters must contain client_secret.',
        ),
      );
    }

    // client_id must be recognised.
    final recognisedClientSecret =
        _recognisedClients[clientIDValue]!['secretID'];
    if (recognisedClientSecret == null) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.unauthorized(
          'client_id "$clientIDValue" is not recognised.',
        ),
      );
    }

    // client_secret must match the recognised value for the  client_id.
    if (recognisedClientSecret != clientSecretValue) {
      return ValidatedClientCredentials(
        jsonResponse: JsonResponse.unauthorized(
          'client_secret "$clientSecretValue" is invalid for client_id "$clientIDValue".',
        ),
      );
    }

    return ValidatedClientCredentials(
      clientID: clientIDValue,
      clientSecret: clientSecretValue,
    );
  }
}

/// Builds [JSON Web Tokens (JWTs)](https://www.jwt.io/).
class _JWTBuilder {
  JWTWithExpiry build(String clientID, Uri audience) {
    if (audience.host.isEmpty) {
      throw ArgumentError.value(
        audience.host,
        'audience.host',
        'must not be empty',
      );
    }

    final JWTAlgorithm algorithm = JWTAlgorithm.HS256;

    final claims = tokenClaims(audience);
    final issuedAt = DateTime.now().toUtc().millisecondsSinceEpoch;
    final accessToken = JWTAccessToken(
      audience: claims.audience,
      clientID: clientID,
      issuedAt: issuedAt,
      issuer: claims.issuer,
      jwtID: DateTime.now().toIso8601String(),
      expirationTime: issuedAt + validDuration,
      scope: _recognisedClients[clientID]!['scope'],
      sub: clientID,
    );

    // TODO check typ value is correct against RFC JWT/JWS specs
    final headerMap = {"alg": algorithm.name, "typ": "JWT"};

    final jwt = JWT(
      accessToken.toJson(),
      issuer: issuer.toString(),
      header: headerMap,
    );

    return (
      jwt: jwt,
      expiryDuration: accessToken.expirationTime - accessToken.issuedAt,
    );
  }

  static ({Uri audience, Uri issuer}) tokenClaims(Uri audience) =>
      (audience: audience, issuer: issuer);

  static final Uri issuer = Uri.parse(
    'https://github.com/weasdown/dispatch/server',
  );

  /// The amount of time the access token will be valid for, in seconds.
  final int validDuration = 600;
}

typedef JWTWithExpiry = ({int expiryDuration, JWT jwt});

// TODO store these in a database instead, and not in plaintext.
final Map<String, Map<String, dynamic>> _recognisedClients = {
  'client_id': {"secretID": "client_secret", "scope": "all"},
  'admin': {"secretID": "admin", "scope": "all"},
  'ed1': {"secretID": "ed1Secret", "scope": "all"},
  'eda1': {"secretID": "eda1Secret", "scope": "all"},
  'ect1': {"secretID": "ect1Secret", "scope": "all"},
};

enum _SupportedGrantType {
  clientCredentials('client_credentials');

  _SupportedGrantType(this.name);

  static bool isSupported(String grantType) => _names.contains(grantType);

  final String name;

  static List<String> get _names => values
      .map((_SupportedGrantType supportedType) => supportedType.name)
      .toList();
}

class ValidatedClientCredentials {
  ValidatedClientCredentials({
    this.clientID,
    this.clientSecret,
    this.jsonResponse,
  });

  final String? clientID;
  final String? clientSecret;

  final JsonResponse? jsonResponse;
}
