import 'dart:convert';

import 'package:dispatch/data/services/local_data_service.dart';
import 'package:dispatch/domain/models/unit/unit.dart';
import 'package:dispatch/domain/models/unit/unit_status.dart';
import 'package:shelf/shelf.dart';

import '../config/constants.dart';
import '../model/json_response.dart';
import 'api.dart';

/// Allows the user to create and update units.
class UnitApi extends Api {
  @override
  List<Endpoint> get endpoints {
    // Gets all units.
    final getUnits = Endpoint(HttpMethod.get, '/', (Request request) {
      log.fine('Getting all units');
      return JsonResponse.ok(_units);
    });

    // Gets a unit by its callsign.
    final getUnit = Endpoint(HttpMethod.get, '/<callsign>', (
      Request request,
      String callsign,
    ) {
      final unit = _units
          .where((unit) => unit.callsign.toString() == callsign)
          .firstOrNull;

      if (unit == null) {
        return Response.notFound('Callsign $callsign not found');
      }

      return JsonResponse.ok(unit);
    });

    // Creates a new unit.
    final createUnit = Endpoint(HttpMethod.post, '/', (Request request) async {
      final body = await request.readAsString();

      late final Map<String, dynamic>? unitJSON;
      try {
        unitJSON = json.decode(body);
      } on FormatException catch (e) {
        return Response.badRequest(
          body: 'Invalid request body: $e',
          headers: Constants.contentTypeJSON,
        );
      }

      late final Unit? unit;
      try {
        unit = Unit.fromJson(unitJSON!);
      } on Exception catch (e) {
        return Response.badRequest(
          body: 'Invalid request body: $e',
          headers: Constants.contentTypeJSON,
        );
      }

      if (_unitInDatabase(unit.callsign)) {
        return Response.badRequest(
          body:
              'Unit with callsign ${unit.callsign} already exists in the database.',
        );
      }

      _units.add(unit); // Store unit
      log.fine('Added new unit to _units');
      log.fine('Now ${_units.length} units in _units');

      late final String? encodedEvent;
      try {
        encodedEvent = json.encode(unit);
      } on JsonUnsupportedObjectError catch (e) {
        return Response.internalServerError(
          body: 'Failed to encode built unit for response: $e.',
        );
      }

      // Respond with newly created unit
      return Response(
        201, // created
        body: encodedEvent,
        headers: Constants.contentTypeJSON,
      );
    });

    // Deletes a unit from the database.
    final deleteUnit = Endpoint(HttpMethod.delete, '/<callsign>', (
      Request request,
      String callsign,
    ) {
      if (!_unitInDatabase(callsign)) {
        log.warning(
          'Could not delete $callsign as requested - not in database',
        );
        return JsonResponse.notFound('No unit found with callsign $callsign');
      }

      _units.removeWhere((Unit unit) => unit.callsign == callsign);
      log.fine('Deleted unit $callsign from the database as per user request.');

      return JsonResponse.ok('Unit $callsign deleted.');
    });

    // Updates the [Unit.status] for a stored unit to use the new [status].
    final updateUnitStatus = Endpoint(HttpMethod.patch, '/<callsign>/<status>', (
      Request request,
      String callsign,
      String status,
    ) {
      if (!_unitInDatabase(callsign)) {
        log.warning(
          'Could not update $callsign as requested - not in database',
        );
        return JsonResponse.notFound('No unit found with callsign $callsign');
      }

      final unitStatus = UnitStatus.values
          .where((UnitStatus unitStatus) => unitStatus.abbreviation == status)
          .firstOrNull;

      if (unitStatus == null) {
        log.warning(
          'Could not update $callsign as requested - unit status $status not recognised',
        );
        return JsonResponse.notFound('Invalid unit status: $status');
      }

      _units
          .where((Unit unit) => unit.callsign == callsign)
          .firstOrNull
          ?.updateStatus(newStatus: unitStatus);

      log.fine(
        'Updated status for unit $callsign to $status as per user request.',
      );

      return JsonResponse.ok('Status for unit $callsign updated to $status.');
    });

    return [getUnits, getUnit, createUnit, deleteUnit, updateUnitStatus];
  }

  bool _unitInDatabase(String callsign) =>
      _units.where((Unit dbUnit) => dbUnit.callsign == callsign).isNotEmpty;

  // TODO convert to storing units in a SQL database.
  final List<Unit> _units = DefaultUnits.allDefaults;
}
