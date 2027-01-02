import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as sio;
import 'package:shelf_router/shelf_router.dart';

import 'middleware/logger.dart';
import 'routes/login.dart';

final class AuthServer {
  AuthServer({required this.port}) {
    log = Logger(runtimeType.toString());
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
  }

  static Uri get defaultAudience =>
      Uri.parse('https://${InternetAddress.loopbackIPv4.host}:1234');

  static int get defaultPort => 4321;

  final String host = 'localhost';

  late final Logger log;

  static FutureOr<Response> _notFoundHandler(Request request) =>
      Response.notFound('Endpoint ${request.url.path} not found');

  final int port;

  Future<void> serve() async {
    // For running in containers, we respect the PORT environment variable.
    log.info('Starting auth server...');

    // Use any available host or container IP (usually `0.0.0.0`).
    final ip = InternetAddress.anyIPv4;

    // Configure routes.
    final router = Router(notFoundHandler: _notFoundHandler)
      ..mount('/login', LoginApi().router.call);

    final handler = Pipeline()
        .addMiddleware(logRequests(logger: logger(log)))
        .addHandler(router.call);

    // For running in containers, we respect the PORT environment variable.
    log.info('Starting auth server...');

    log.finer('Using port $port for auth server');
    final server = await sio.serve(handler, ip, port);
    log.info(
      'Auth server listening ${ip == InternetAddress.anyIPv4 ? 'for any IPv4 address ' : ''}on port ${server.port}',
    );
  }

  String get tokenEndpoint => '/token';
}

extension StringBase64Encode on String {
  // String encodeAsBase64() => base64.encode(utf8.encode(this));

  String encodeAsBase64URL() => base64Url.encode(utf8.encode(this));
}

extension MapBase64Encode on Map<String, Object?> {
  // String encodeAsBase64() => json.encode(this).encodeAsBase64();

  String encodeAsBase64URL() => json.encode(this).encodeAsBase64URL();
}
