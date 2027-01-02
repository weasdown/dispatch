import 'dart:convert';

import 'package:dispatch/domain/models/unit/unit.dart';
import 'package:dispatch/domain/models/unit/unit_status.dart';
import 'package:dispatch_server/dispatch_server.dart';
import 'package:dispatch_server/model/login/login.dart';
import 'package:dispatch_server/routes/api.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../domain/models/event/event.dart';
import '../../../utils/result.dart';

/// Adds the `Authentication` header to a header configuration.
typedef AuthHeaderProvider = String? Function();

typedef RequestHeaders = Map<String, String>?;

final class ApiClient {
  ApiClient({required this.client, required this._host, required this._port})
    : _authHeaderProvider = _getBearerToken;

  AuthHeaderProvider? _authHeaderProvider;

  set authHeaderProvider(AuthHeaderProvider authHeaderProvider) {
    _authHeaderProvider = authHeaderProvider;
  }

  WebSocketChannel? _channel;

  WebSocketChannel? get channel => _channel;

  Uri get _channelUri => Uri(scheme: 'ws', host: _host, port: _port);

  final http.Client client;

  WebSocketChannel connect() {
    _channel = WebSocketChannel.connect(_channelUri);
    return channel!;
  }

  Map<String, String>? get _defaultHeaders =>
      _withAuthHeader({'Accept': 'application/json'});

  /// Sends an HTTP GET request to the specified endpoint path then converts the
  /// response from a JSON to a [T] using [fromJson].
  Future<Result<T>> _get<T extends Object>(
    String path,
    String itemType,
    T Function(http.Response) fromJson,
  ) async => _sendRequest(HttpMethod.get, path, itemType, fromJson);

  // FIXME fix adding of bearer token to requests
  static String? _getBearerToken() => 'Bearer ${Constants.token}';

  /// Gets a single [Event] by its [Event.id].
  /// The full event ID must be given, e.g. `S2612080001`. This avoids any ambiguity between events across different days with the same last four digits.
  ///
  /// Example response:
  /// ```json
  /// {
  ///     "id": "S2612080001",
  ///     "noc": {
  ///         "category": 3,
  ///         "priority": 2,
  ///         "description": "Fall, Injuries unknown"
  ///     },
  ///     "status": {
  ///         "category": 3,
  ///         "priority": 2,
  ///         "description": "Fall, Injuries unknown"
  ///     },
  ///     "location": [
  ///         51.748863260384894,
  ///         -1.261667647754695
  ///     ],
  ///     "address": {
  ///         "flatNumberOrName": "Next",
  ///         "buildingName": "Westgate Shopping Centre",
  ///         "townOrCity": "Oxford"
  ///     },
  ///     "assignedUnits": [],
  ///     "patients": [],
  ///     "category": 3
  /// }
  /// ```
  Future<Result<Event>> getEvent(EventID id) async => _get(
    '/event/$id',
    'event',
    (http.Response response) => Event.fromJson(parseBodyMap(response)),
  );

  // TODO add query parameter search filters for certain nodes, event types, priorities.
  /// Gets all [Event]s.
  /// If search filters are provided using query parameters, only events matching the filters will be returned.
  ///
  /// Example response:
  /// ```json
  /// [
  ///     {
  ///         "id": "S2612150001",
  ///         "noc": {
  ///             "category": 3,
  ///             "priority": 2,
  ///             "description": "Fall, Injuries unknown"
  ///         },
  ///         "status": {
  ///             "category": 3,
  ///             "priority": 2,
  ///             "description": "Fall, Injuries unknown"
  ///         },
  ///         "location": [
  ///             51.748863260384894,
  ///             -1.261667647754695
  ///         ],
  ///         "address": {
  ///             "flatNumberOrName": "Next",
  ///             "buildingName": "Westgate Shopping Centre",
  ///             "townOrCity": "Oxford"
  ///         },
  ///         "assignedUnits": [],
  ///         "patients": [],
  ///         "category": 3
  ///     }
  /// ]
  /// ```
  Future<Result<List<Event>>> getEvents() async => _get<List<Event>>(
    '/event',
    'events',
    (http.Response response) =>
        List<Map<String, dynamic>>.from(jsonDecode(response.body))
            .map((Map<String, dynamic> eventJSON) => Event.fromJson(eventJSON))
            .toList(),
  );

  /// Gets a single [Unit] by its [Unit.callsign].
  ///
  /// Example response:
  /// ```json
  /// {
  ///     "callsign": "NA136",
  ///     "vehicleType": "DCA",
  ///     "location": [
  ///         51.599550017653954,
  ///         -1.3546660181648091
  ///     ]
  /// }
  /// ```
  Future<Result<Unit>> getUnit(String callsign) async => _get<Unit>(
    '/unit/$callsign',
    'unit',
    (http.Response response) => Unit.fromJson(parseBodyMap(response)),
  );

  // TODO add query parameter search filters for only logged on units, or certain unit types or nodes.
  /// Gets all known [Unit]s (whether logged on or not).
  ///
  /// Example response:
  /// ```json
  /// [
  ///     {
  ///         "callsign": "NA136",
  ///         "vehicleType": "DCA",
  ///         "location": [
  ///             51.599550017653954,
  ///             -1.3546660181648091
  ///         ]
  ///     },
  ///     {
  ///         "callsign": "NA206",
  ///         "vehicleType": "DCA",
  ///         "location": [
  ///             51.599550017653954,
  ///             -1.3546660181648091
  ///         ]
  ///     }
  /// ]
  /// ```
  Future<Result<List<Unit>>> getUnits() async => _get<List<Unit>>(
    '/unit',
    'units',
    (http.Response response) =>
        List<Map<String, dynamic>>.from(jsonDecode(response.body))
            .map((Map<String, dynamic> unitJSON) => Unit.fromJson(unitJSON))
            .toList(),
  );

  final String _host;

  Logger get _log {
    final log = Logger('ApiClient');
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
    return log;
  }

  // TODO add example response
  /// Logs the user into the server.
  Future<Result<LoginResponse>> login(LoginRequest loginRequest) async => _post(
    '/login',
    'login response',
    jsonEncode(loginRequest),
    (http.Response response) => LoginResponse.fromJson(parseBodyMap(response)),
  );

  /// Sends an HTTP PATCH request to the specified endpoint path then converts
  /// the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> _patch<T extends Object>(
    String path,
    String itemType,
    T Function(http.Response) fromJson,
  ) async => _sendRequest(HttpMethod.patch, path, itemType, fromJson);

  final int _port;

  /// Sends an HTTP POST request to the specified endpoint path then converts
  /// the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> _post<T extends Object>(
    String path,
    String itemType,
    Object body,
    T Function(http.Response) fromJson,
  ) async =>
      _sendRequest(HttpMethod.post, path, itemType, fromJson, body: body);

  /// Sends an HTTP request of the specified type to the specified endpoint path,
  /// then converts the esponse from a JSON to a [T] using [fromJson].
  Future<Result<T>> _sendRequest<T extends Object>(
    HttpMethod method,
    String path,
    String itemType,
    T Function(http.Response) fromJson, {
    Object? body,
  }) async {
    try {
      final url = _urlWithPath(path);

      _log.fine('Sending $method request to $url');
      final response = switch (method) {
        HttpMethod.get => await client.get(url, headers: _defaultHeaders),
        HttpMethod.post => await client.post(
          url,
          headers: _defaultHeaders,
          body: body,
        ),
        HttpMethod.patch => await client.patch(
          url,
          headers: _defaultHeaders,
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
      _log.info('Got error: $error');
      return Result.error(
        http.ClientException('Failed to fetch $itemType - got error $error '),
      );
    } finally {
      client.close();
    }
  }

  Stream get stream => channel!.stream;

  void get requestEvents => channel!.sink.add('events');

  void get requestUnits => channel!.sink.add('units');

  // TODO add example response to doc
  /// Update a known [Unit], setting its attribute values to those in [updates].
  Future<Result<String>> updateUnitStatus({
    required String callsign,
    required UnitStatus newStatus,
  }) async => _patch(
    '/unit/$callsign/${newStatus.abbreviation}',
    'unit status',
    (http.Response response) => parseBodyString(response),
  );

  // TODO convert to HTTPS once supported by server.
  /// Returns an HTTP URL for the server endpoint with the given [path].
  Uri _urlWithPath(String path) => Uri.http('$_host:$_port', path);

  Map<String, String>? _withAuthHeader(Map<String, String> headers) {
    final authHeader = _authHeaderProvider?.call();
    if (authHeader != null) {
      headers['Authorization'] = authHeader;
    } else {
      throw ArgumentError.notNull('authHeader');
    }
    return headers;
  }
}

T parseBody<T>(http.Response response) => jsonDecode(response.body) as T;

Map<String, dynamic> parseBodyMap(http.Response response) =>
    parseBody<Map<String, dynamic>>(response);

String parseBodyString(http.Response response) => response.body;
