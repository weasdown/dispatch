import 'dart:convert';

import 'package:dispatch_server/config/constants.dart';
import 'package:dispatch_server/routes/api.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

import '../../../utils/result.dart';
import 'search_filters.dart';

base class ApiClient {
  ApiClient({
    http.Client? client,
    required this.host,
    required this.port,
    this._authHeaderProvider,
  }) : client = client ?? http.Client() {
    log = Logger(runtimeType.toString());
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
  }

  AuthHeaderProvider? _authHeaderProvider;

  AuthHeaderProvider? get authHeaderProvider => _authHeaderProvider;

  set authHeaderProvider(AuthHeaderProvider authHeaderProvider) =>
      _authHeaderProvider = authHeaderProvider;

  final http.Client client;

  final Map<String, String> _defaultHeaders = {
    'Accept': Constants.contentTypeJSONValue,
  };

  Map<String, String>? get _defaultHeadersWithAuth =>
      _withAuthHeader(_defaultHeaders);

  /// Sends an HTTP GET request to the specified endpoint path then converts the
  /// response from a JSON to a [T] using [fromJson].
  Future<Result<T>> get<T extends Object>(
    String path,
    String itemType,
    T Function(http.Response) fromJson, [
    SearchFilters<T>? filters,
  ]) async => await sendRequest(HttpMethod.get, path, itemType, fromJson);

  final String host;

  late Logger log;

  T _parseBody<T>(http.Response response) => jsonDecode(response.body) as T;

  Map<String, dynamic> parseBodyMap(http.Response response) =>
      _parseBody<Map<String, dynamic>>(response);

  String parseBodyString(http.Response response) => response.body;

  /// Sends an HTTP PATCH request to the specified endpoint path then converts
  /// the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> patch<T extends Object>(
    String path,
    String itemType,
    T Function(http.Response) fromJson,
  ) async => await sendRequest(HttpMethod.patch, path, itemType, fromJson);

  final int port;

  /// Sends an HTTP POST request to the specified endpoint path then converts
  /// the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> post<T extends Object>(
    String path,
    String itemType,
    Object body,
    T Function(http.Response) fromJson,
  ) async =>
      await sendRequest(HttpMethod.post, path, itemType, fromJson, body: body);

  /// Sends an HTTP request of the specified type to the specified endpoint path,
  /// then converts the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> sendRequest<T extends Object>(
    HttpMethod method,
    String path,
    String itemType,
    T Function(http.Response) fromJson, {
    Object? body,
    SearchFilters<T>? filters,
  }) async {
    try {
      final url = _urlWithPath(path);

      log.fine('Sending $method request to $url');

      final headers = url.path == '/login'
          ? _defaultHeaders // AuthServer's /login endpoint does not require an authorization header.
          : _defaultHeadersWithAuth;

      final response = switch (method) {
        HttpMethod.get => await client.get(url, headers: headers),
        HttpMethod.post => await client.post(url, headers: headers, body: body),
        HttpMethod.patch => await client.patch(
          url,
          headers: headers,
          body: body,
        ),
        _ => throw UnimplementedError(
          'Sending requests with HTTP method $method is not yet implemented.',
        ),
      };

      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.

        return Result<T>.ok(fromJson(response));
      } else {
        // If the server did not return a 200 OK response,
        // then throw an exception.
        return Result.error(
          http.ClientException(
            'Failed to fetch $itemType - got status code ${response.statusCode} '
            'and body:\n${parseBodyMap(response)}',
          ),
        );
      }
    } on Exception catch (error) {
      log.info('Got error: $error');
      return Result.error(
        http.ClientException('Failed to fetch $itemType - got error $error '),
      );
    } finally {
      client.close();
    }
  }

  // TODO convert to HTTPS once supported by server.
  /// Returns an HTTP URL for the server endpoint with the given [path].
  Uri _urlWithPath(String path) => Uri.http('$host:$port', path);

  Map<String, String>? _withAuthHeader(Map<String, String> headers) {
    final authHeader = authHeaderProvider?.call();
    if (authHeader != null) {
      headers['Authorization'] = authHeader;
    } else {
      throw ArgumentError.notNull('authHeader');
    }
    return headers;
  }
}

/// Adds the `Authentication` header to a header configuration.
typedef AuthHeaderProvider = String? Function();
