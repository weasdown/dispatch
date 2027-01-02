import 'dart:convert';

import 'package:dispatch_server/dispatch_server.dart';
import 'package:dispatch_server/routes/api.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../domain/models/event/event.dart';
import '../../../domain/models/unit/unit.dart';
import '../../../domain/models/unit/unit_status.dart';
import '../../../utils/result.dart';
import 'api_client.dart';
import 'search_filters.dart';

typedef RequestHeaders = Map<String, String>?;

final class DispatchApiClient extends ApiClient {
  DispatchApiClient({
    required super.client,
    required super.host,
    required super.port,
  }) : super(authHeaderProvider: _getBearerToken);

  WebSocketChannel? _channel;

  WebSocketChannel? get channel => _channel;

  Uri get _channelUri => Uri(scheme: 'ws', host: host, port: port);

  WebSocketChannel connect() {
    _channel = WebSocketChannel.connect(_channelUri);
    return channel!;
  }

  /// Sends an HTTP GET request to the specified endpoint path then converts the
  /// response from a JSON to a [T] using [fromJson].
  Future<Result<T>> _get<T extends Object>(
    String path,
    String itemType,
    T Function(http.Response) fromJson, [
    SearchFilters<T>? filters,
  ]) async => await sendRequest(HttpMethod.get, path, itemType, fromJson);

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
  Future<Result<List<Event>>> getEvents([EventSearchFilters? filters]) async =>
      _get<List<Event>>(
        '/event',
        'events',
        (http.Response response) =>
            List<Map<String, dynamic>>.from(jsonDecode(response.body))
                .map(
                  (Map<String, dynamic> eventJSON) => Event.fromJson(eventJSON),
                )
                .toList(),
        filters,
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
  Future<Result<List<Unit>>> getUnits([UnitSearchFilters? filters]) async =>
      _get<List<Unit>>(
        '/unit',
        'units',
        (http.Response response) =>
            List<Map<String, dynamic>>.from(jsonDecode(response.body))
                .map((Map<String, dynamic> unitJSON) => Unit.fromJson(unitJSON))
                .toList(),
        filters,
      );

  // TODO add example response
  /// Logs the user into the server.
  Future<Result<LoginResponse>> login(LoginRequest loginRequest) async => _post(
    '/login',
    'login response',
    jsonEncode(loginRequest),
    (http.Response response) => LoginResponse.fromJson(parseBodyMap(response)),
  );

  Stream get stream => channel!.stream;

  void get requestEvents => channel!.sink.add('events');

  void get requestUnits => channel!.sink.add('units');

  // TODO add example response to doc
  /// Update a known [Unit], setting its attribute values to those in [updates].
  Future<Result<String>> updateUnitStatus({
    required String callsign,
    required UnitStatus newStatus,
  }) async => patch(
    '/unit/$callsign/${newStatus.abbreviation}',
    'unit status',
    (http.Response response) => parseBodyString(response),
  );
}
