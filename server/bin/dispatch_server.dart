import 'dart:io';

import 'package:dispatch_server/auth_server.dart';
import 'package:dispatch_server/middleware/auth.dart';
import 'package:dispatch_server/middleware/logger.dart';
import 'package:dispatch_server/routes/event.dart';
import 'package:dispatch_server/routes/login.dart';
import 'package:dispatch_server/routes/unit.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

// Configure routes.
final _router = Router()
  ..mount('/event', EventApi().router.call)
  ..mount('/unit', UnitApi().router.call)
  ..mount('/login', LoginApi().router.call);

void main(List<String> args) async {
  final log = getLogger('root');

  // Use any available host or container IP (usually `0.0.0.0`).
  final ip = InternetAddress.anyIPv4;

  // Configure a pipeline that logs requests.
  final handler = Pipeline()
      .addMiddleware(logRequests(logger: logger(log)))
      .addMiddleware(authRequests())
      .addHandler(_router.call);

  // For running in containers, we respect the PORT environment variable.
  log.info('Starting server...');
  final apiPort = int.parse(Platform.environment['PORT'] ?? '8080');
  log.finer('Using port $apiPort for server');

  // Build and start the auth server.
  final authServer = AuthServer(
    audienceHost: InternetAddress.loopbackIPv4.host,
    audiencePort: apiPort,
  );
  await authServer.serve();

  // Start main API server.
  final server = await serve(handler, ip, apiPort);
  log.info(
    'Server listening ${ip == InternetAddress.anyIPv4 ? 'for any IPv4 address ' : ''}on port ${server.port}',
  );
}
