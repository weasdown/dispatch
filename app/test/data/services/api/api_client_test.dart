import 'package:dispatch/data/services/api/dispatch_api_client.dart';
import 'package:dispatch/domain/models/event/event.dart';
import 'package:dispatch/domain/models/unit/unit.dart';
import 'package:dispatch/domain/models/unit/unit_status.dart';
import 'package:dispatch/utils/result.dart';
import 'package:dispatch_server/model/login/login.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

void main() {
  // FIXME complete issue #88 first
  // final server = DispatchServer();

  // TODO: add a way to reset the server's events back to a known state for each test. Will need a new reset endpoint on server that must only be used for testing, or stop the server at the end of each test.
  late DispatchApiClient apiClient;
  setUp(() async {
    apiClient = DispatchApiClient(
      client: http.Client(),
      // TODO reinstate setting of host and port from server instance once #88 complete
      // host: server.host,
      // port: server.port,
      host: 'localhost',
      port: 1234,
    );
  });

  group('Events', () {
    group('Read', () {
      group('getEvent', () {
        test('Valid id', () async {
          final expectID = EventID(id: 3130);

          final eventResult = await apiClient.getEvent(EventID(id: 3130));
          expect(eventResult, isA<Result>());
          expect(eventResult, isA<Result<Event>>());
          expect(eventResult, isA<Ok<Event>>());

          final event = (eventResult as Ok<Event>).value;
          final actualID = event.id;
          expect(actualID, expectID);
        });
      });

      group('getEvents', () {
        test('All events retrieved', () async {
          final eventsResult = await apiClient.getEvents();
          expect(eventsResult, isA<Result>());
          expect(eventsResult, isA<Result<List<Event>>>());
          expect(eventsResult, isA<Ok<List<Event>>>());

          final events = (eventsResult as Ok<List<Event>>).value;
          expect(events.length, 7);
        });
      });
    });
  });

  group('Units', () {
    group('Read', () {
      group('getUnit', () {
        test('Valid id', () async {
          final expectCallsign = 'NA136';

          final unitResult = await apiClient.getUnit('NA136');
          expect(unitResult, isA<Result>());
          expect(unitResult, isA<Result<Unit>>());
          expect(unitResult, isA<Ok<Unit>>());

          final unit = (unitResult as Ok<Unit>).value;
          final actualCallsign = unit.callsign;
          expect(actualCallsign, expectCallsign);
        });
      });

      group('getUnits', () {
        test('All units retrieved', () async {
          final unitsResult = await apiClient.getUnits();
          expect(unitsResult, isA<Result>());
          expect(unitsResult, isA<Result<List<Unit>>>());
          expect(unitsResult, isA<Ok<List<Unit>>>());

          final units = (unitsResult as Ok<List<Unit>>).value;
          expect(units.length, 9);
        });
      });
    });

    group('Update', () {
      group('updateUnitStatus', () {
        test('Unit status updated', () async {
          final updateResult = await apiClient.updateUnitStatus(
            callsign: 'NA136',
            newStatus: UnitStatus.as,
          );
          expect(updateResult, isA<Result>());
          expect(updateResult, isA<Result<String>>());
          expect(updateResult, isA<Ok<String>>());

          final resultValue = (updateResult as Ok<String>).value;
          expect(resultValue.length, 1);
          expect(
            resultValue,
            containsValue(
              'Updated status for unit NA136 to UnitStatus.as as per user request.',
            ),
          );
        });
      });
    });
  });

  // TODO add group for login API
  group('Login', () {
    group('login', () {
      final validCredentials = LoginRequest(
        email: 'email@example.com',
        password: 'password',
      );
      final emptyCredentials = LoginRequest(email: '', password: '');
      final invalidCredentials = LoginRequest(
        email: 'email@example.com',
        password: 'WRONG_PASSWORD',
      );

      test('Valid login', () async {
        final expectESR = 33277248;
        final expectToken =
            'e1c37dfd973353b78bb71df050e2c6e72d53034e148920383968ae49b96f1fd2';

        final loginResult = await apiClient.login(validCredentials);
        expect(loginResult, isA<Result>());
        expect(loginResult, isA<Result<LoginResponse>>());
        expect(loginResult, isA<Ok<LoginResponse>>());

        final loginResponse = (loginResult as Ok<LoginResponse>).value;
        expect(loginResponse.esr, expectESR);
        expect(loginResponse.token, expectToken);
      });

      test('Empty/invalid credentials', () async {
        for (LoginRequest credentials in [
          emptyCredentials,
          invalidCredentials,
        ]) {
          final loginResult = await apiClient.login(credentials);
          expect(loginResult, isA<Result>());
          expect(loginResult, isA<Result<LoginResponse>>());
          expect(loginResult, isA<Error<LoginResponse>>());

          // TODO check response code

          final error = (loginResult as Error<LoginResponse>).error;
          expect(error.toString().contains('Invalid credentials'), isTrue);
        }
      });
    });
  });
}
