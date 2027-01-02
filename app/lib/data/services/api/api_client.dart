import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

base class ApiClient {
  ApiClient({
    required this.client,
    required this.host,
    required this.port,
    this._authHeaderProvider,
  }) {
    log = Logger(runtimeType.toString());
    log.onRecord.listen(
      // ignore: avoid_print
      (LogRecord r) => print("${r.loggerName} ${r.level} ${r.message}"),
    );
  }

  AuthHeaderProvider? _authHeaderProvider;

  AuthHeaderProvider? get authHeaderProvider => _authHeaderProvider;

  set authHeaderProvider(AuthHeaderProvider authHeaderProvider) =>
      _authHeaderProvider = authHeaderProvider;

  final http.Client client;

  final String host;

  late Logger log;

  final int port;
}

/// Adds the `Authentication` header to a header configuration.
typedef AuthHeaderProvider = String? Function();
