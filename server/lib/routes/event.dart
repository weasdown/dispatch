import 'dart:convert';

import 'package:dispatch/data/services/local_data_service.dart';
import 'package:dispatch/domain/models/event/event.dart';
import 'package:shelf/shelf.dart';

import '../config/constants.dart';
import '../model/json_response.dart';
import 'api.dart';

/// Allows the user to create and update events.
class EventApi extends Api {
  int _currentIDNum = 0;

  @override
  List<Endpoint> get endpoints {
    // Get all events.
    final getEvents = Endpoint(HttpMethod.get, '/', (Request request) {
      return JsonResponse.ok(_events);
    });

    // Get an event by its ID.
    final getEvent = Endpoint(HttpMethod.get, '/<id>', (
      Request request,
      String id,
    ) {
      final event = _events
          .where((event) => event.id.toString() == id)
          .firstOrNull;

      if (event == null) {
        return Response.notFound('Invalid ID');
      }

      return JsonResponse.ok(event);
    });

    // Create a new event.
    final createEvent = Endpoint(HttpMethod.post, '/', (Request request) async {
      final body = await request.readAsString();

      late final Map<String, dynamic>? eventJSON;
      try {
        eventJSON = json.decode(body);
      } on FormatException catch (e) {
        return Response.badRequest(
          body: 'Invalid request body: $e',
          headers: Constants.contentTypeJSON,
        );
      }

      late final Event? event;
      try {
        event = Event.fromJson(eventJSON!);
      } on Exception catch (e) {
        return Response.badRequest(
          body: 'Invalid request body: $e',
          headers: Constants.contentTypeJSON,
        );
      }

      _events.add(event); // Store event

      late final String? encodedEvent;
      try {
        encodedEvent = json.encode(event);
      } on JsonUnsupportedObjectError catch (e) {
        return Response.internalServerError(
          body: 'Failed to encode built event for response: $e.',
        );
      }

      // Respond with newly created event
      return Response(
        201, // created
        body: encodedEvent,
        headers: Constants.contentTypeJSON,
      );
    });

    return [getEvents, getEvent, createEvent];
  }

  // TODO convert to storing events in a SQL database.
  /// Events are kept in memory for demo purposes.
  final List<Event> _events = DefaultEvents.allDefaults;

  /// Used to generate IDs for events.
  int get nextIDNum {
    _currentIDNum = _currentIDNum += 1;
    return _currentIDNum;
  }
}
