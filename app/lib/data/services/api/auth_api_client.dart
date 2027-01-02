import 'dart:convert';

import 'package:dispatch/utils/result.dart';
import 'package:dispatch_server/model/login/login.dart';
import 'package:http/http.dart' as http;

import 'api_client.dart';

final class AuthApiClient extends ApiClient {
  AuthApiClient({
    required super.client,
    required super.host,
    required super.port,
  }) : super();

  // TODO add example response
  /// Logs the user into the server.
  Future<Result<LoginResponse>> login(LoginRequest loginRequest) async => post(
    '/login',
    'login response',
    jsonEncode(loginRequest),
    (http.Response response) => LoginResponse.fromJson(parseBodyMap(response)),
  );
}
