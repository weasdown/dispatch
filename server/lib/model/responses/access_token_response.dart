import 'package:json_annotation/json_annotation.dart';

part 'access_token_response.g.dart';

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
