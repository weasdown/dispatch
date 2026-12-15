import 'package:dispatch/data/services/api/api_client.dart';
import 'package:dispatch/domain/models/event/event.dart';
import 'package:dispatch/utils/result.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

void main() {
  // final server = DispatchServer(); // FIXME complete issue #88 first

  late ApiClient apiClient;
  setUp(() async {
    apiClient = ApiClient(
      client: http.Client(),
      // TODO reinstate setting of host and port from server instance once #88 complete
      // host: server.host,
      // port: server.port,
      host: 'localhost',
      port: 1234,
    );
  });

  group('getEvent', () {
    test('Valid id', () async {
      final eventID = EventID.fromString('S2612080001');

      final eventResult = await apiClient.getEvent(eventID);
      expect(eventResult, isA<Result>());
      expect(eventResult, isA<Result<Event>>());

      expect(eventID.date, DateTime(2026, 12, 8));
      expect(eventID.id, 1234);
    });
  });

  group('getEvents', () {
    test('All events retrieved', () async {
      final eventsResult = await apiClient.getEvents();
      expect(eventsResult, isA<Result>());
      expect(eventsResult, isA<Result<List<Event>>>());
    });
  });
}
