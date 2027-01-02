import 'package:json_annotation/json_annotation.dart';

part 'oauth2.g.dart';

abstract class AccessToken {
  // String sign();
  // => jwt.sign(
  //   SecretKey(_secretKey, isBase64Encoded: true),
  //   algorithm: JWTAlgorithm.HS256,
  // );
}

/// [RFC 9068](https://www.rfc-editor.org/info/rfc9068/) defines required claims
/// — iss, exp, aud, sub, client_id, iat, jti — and a standard scope claim.
/// See https://oauth.net/2/jwt-access-tokens/.
@JsonSerializable()
final class JWTAccessToken implements AccessToken {
  const JWTAccessToken({
    required this.audience,
    required this.clientID,
    required this.issuedAt,
    required this.issuer,
    required this.jwtID,
    required this.expirationTime,
    required this.scope,
    required this.sub,
  });

  @JsonKey(name: 'aud')
  final Uri audience;

  @JsonKey(name: 'client_id')
  final String clientID;

  factory JWTAccessToken.fromJson(Map<String, Object?> json) =>
      _$JWTAccessTokenFromJson(json);

  /// The UNIX timestamp for the datetime at which this token was issued.
  @JsonKey(name: 'iat')
  final int issuedAt;

  @JsonKey(name: 'iss')
  final Uri issuer;

  @JsonKey(name: 'jti')
  final String jwtID;

  /// The UNIX timestamp for the datetime at which this token will expire.
  @JsonKey(name: 'exp')
  final int expirationTime;

  @JsonKey(name: 'scope')
  final String scope;

  @JsonKey(name: 'sub')
  final String sub;

  Map<String, Object?> toJson() => _$JWTAccessTokenToJson(this);
}
