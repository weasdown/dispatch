import 'dart:io';

import 'package:args/args.dart';
import 'package:dispatch_server/auth_server.dart';
import 'package:dispatch_server/middleware/logger.dart';
import 'package:logging/logging.dart';

void main(List<String> args) async {
  final log = getLogger('root');

  final (:port, :audience) = _parseArgs(args, log);

  // Build and start the auth server.
  final authServer = AuthServer(port: port, audience: audience);
  await authServer.serve();
}

({Uri audience, int port}) _parseArgs(List<String> args, Logger log) {
  // Parse command line arguments.
  final parser = ArgParser();
  // Option for the port that the server will serve on.
  parser.addOption(
    'port',
    abbr: 'p',
    // callback: (port) => log.info('Got auth port $port'),
  );

  // Option for the audience URI that will be used for the aud claim in generated bearer tokens.
  parser.addOption(
    'audience',
    abbr: 'a',
    // callback: (audienceValue) => log.info('Got audience $audienceValue'),
  );

  final results = parser.parse(args);

  final portValue = results.option('port');
  final port = int.parse(
    portValue ??
        Platform.environment['AUTH_PORT'] ??
        AuthServer.defaultPort.toString(),
  );

  final audienceValue = results.option('audience');
  final audience = Uri.parse(
    audienceValue ??
        Platform.environment['AUDIENCE'] ??
        AuthServer.defaultAudience.toString(),
  );

  return (audience: audience, port: port);
}
