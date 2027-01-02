import 'package:dispatch/data/services/api/auth_api_client.dart';
import 'package:dispatch/utils/result.dart';
import 'package:dispatch_server/auth_server.dart';
import 'package:dispatch_server/model/login/login.dart';
import 'package:test/test.dart';

void main() {
  final authServer = AuthServer(port: 4321)..serve();

  late AuthApiClient authApiClient;
  setUp(() async {
    authApiClient = AuthApiClient(host: authServer.host, port: authServer.port);
  });

  // TODO complete group for login API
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

        final loginResult = await authApiClient.login(validCredentials);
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
          final loginResult = await authApiClient.login(credentials);
          expect(loginResult, isA<Result>());
          expect(loginResult, isA<Result<LoginResponse>>());
          expect(loginResult, isA<Error<LoginResponse>>());

          // TODO check response code

          final error = (loginResult as Error<LoginResponse>).error;
          expect(error.toString(), contains('Invalid credentials'));
        }
      });
    });
  });
}
