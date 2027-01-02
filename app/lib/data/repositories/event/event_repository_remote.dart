import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:logging/logging.dart';

import '../../../domain/models/event/event.dart';
import '../../../domain/models/event/remark.dart';
import '../../../domain/models/event/status.dart';
import '../../../domain/models/location/address.dart';
import '../../../domain/models/person/patient.dart';
import '../../../domain/models/unit/unit.dart';
import '../../../utils/result.dart';
import '../../services/api/dispatch_api_client.dart';
import '../../services/local_data_service.dart';
import 'event_repository.dart';

/// Remote implementation of EventRepository
class EventRepositoryRemote extends EventRepository {
  EventRepositoryRemote({
    required this._apiClient,
    required this._localDataService,
  }) : _currentIDNum = 100;

  @override
  Future<Result<void>> addEvent(Event event) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> addPatientToEvent(
    EventID eventID,
    Patient patient,
  ) async => throw UnimplementedError();

  @override
  Future<Result<void>> addRemark(Remark remark) async =>
      throw UnimplementedError();

  @override
  Future<Result<List<Event>>> get allEvents => eventsList;

  final DispatchApiClient _apiClient;

  // TODO implement allEvents getter (may need to be a List<Event> from a provider rather than a Stream)
  // /// Get a continuous stream of all the events.
  // Stream<Event> get allEvents;

  Future<void> createEvent({
    required Address address,
    required LatLng location,
    required NOC noc,
  }) async {
    throw UnimplementedError();
  }

  int _currentIDNum;

  @override
  Event get defaultC1 => _localDataService.defaultC1;

  @override
  Future<Result<Timer>> dispatchUnit(Unit unit) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<Event>> eventByID(EventID id) async {
    throw UnimplementedError();
  }

  @override
  Event? eventForUnit(Unit unit) {
    throw UnimplementedError();
  }

  @override
  List<EventID> get eventIDs => throw UnimplementedError();

  final List<Event> _events = List<Event>.empty(growable: true);

  Future<Result<List<Event>>> get eventsList async {
    throw UnimplementedError();
  }

  bool _isInitialized = false; // Only create default event once.

  final LocalDataService _localDataService;

  Logger get _log => Logger('EventRepositoryLocal')..level = Level.ALL;

  @override
  int get nextIDNum {
    throw UnimplementedError();
  }

  @override
  void onAutoCat1() {
    throw UnimplementedError();
  }

  /// Gets a [Result.ok] holding a random event from `_events`.
  @override
  Future<Result<Event?>> get selectedEvent async {
    throw UnimplementedError();
  }

  @override
  Future<Result<Event>> selectEvent(Event event) async {
    throw UnimplementedError();
  }

  Event? _selectedEvent;

  int _sequentialId = 0; // Used to generate IDs for events.

  @override
  Future<Result<void>> setNOC(EventID id, NOC noc) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> standdownUnit(Unit unit) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> updateEvent(EventID id, Event newEvent) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> updatePatientForEvent(Patient patient) async {
    throw UnimplementedError();
  }
}

extension AddRemarks on Event {
  void addRemarks(Iterable<Remark> remarks) {
    for (final remark in remarks) {
      addRemark(remark);
    }
  }
}
