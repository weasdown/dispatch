import 'dart:convert';

import 'package:dispatch/domain/models/unit/unit.dart';
import 'package:dispatch_server/dispatch_server.dart';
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
  Future<Result<Event>> getEvent(EventID id) async {
    try {
      final url = _urlWithPath('/event/$id');

      _log.fine('Sending GET request to $url');
      final response = await http.get(
        url,
        headers: _withAuthHeader({'Accept': 'application/json'}),
      );

      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.
        late final Event event;
        event = Event.fromJson(parseBodyMap(response));

        return Result<Event>.ok(event);
      } else {
        // If the server did not return a 200 OK response,
        // then throw an exception.
        return Result.error(
          http.ClientException(
            'Failed to fetch event - got status code ${response.statusCode}',
          ),
        );
      }
    } on Exception catch (error) {
      _log.info('Got error: $error');
      return Result.error(
        http.ClientException('Failed to fetch event - got error $error'),
      );
    } finally {
      client.close();
    }
  }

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
  Future<Result<List<Event>>> getEvents() async {
    late http.Response response;
    try {
      final url = _urlWithPath('/event');

      _log.fine('Sending GET request to $url');
      response = await http.get(
        url,
        headers: _withAuthHeader({'Accept': 'application/json'}),
      );

      if (response.statusCode == 200) {
        // If the server did return a 200 OK response,
        // then parse the JSON.
        final eventsJSON = List<Map<String, dynamic>>.from(
          jsonDecode(response.body),
        );
        final events = eventsJSON
            .map((Map<String, dynamic> eventJSON) => Event.fromJson(eventJSON))
            .toList();
        return Result<List<Event>>.ok(events);
      } else {
        // If the server did not return a 200 OK response,
        // then throw an exception.
        _log.finer('Got status code ${response.statusCode}');
        return Result.error(
          http.ClientException(
            'Failed to fetch events - got status code ${response.statusCode} '
            'and body:\n${parseBodyMap(response)}',
          ),
        );
      }
    } on Exception catch (error) {
      _log.info('Got error: $error');
      return Result.error(
        http.ClientException(
          'Failed to fetch events - got status code ${response.statusCode}, error $error',
        ),
      );
    } finally {
      client.close();
    }
  }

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
  Future<Result<Unit>> getUnit(String callsign) async {
    throw UnimplementedError('ApiClient.getUnit() is not yet implemented.');
  }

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
  Future<Result<List<Unit>>> getUnits() async {
    throw UnimplementedError('ApiClient.getUnits() is not yet implemented.');
  }

  final String _host;

  Logger get _log {
    final log = Logger('ApiClient');
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
    return log;
  }

  final int _port;

  Stream get stream => channel!.stream;

  void get requestEvents => channel!.sink.add('events');

  void get requestUnits => channel!.sink.add('units');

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
