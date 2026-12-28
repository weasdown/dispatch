import 'package:logging/logging.dart';
import 'package:shelf_router/shelf_router.dart';

abstract class Api {
  Logger get log => Logger(runtimeType.toString());

  Router get router;
}

final class Endpoint {
  Endpoint(this.method, this.route, this.handler);

  Function handler;

  HttpMethod method;

  String route;
}

enum HttpMethod {
  connect,
  delete,
  get,
  head,
  options,
  query,
  patch,
  post,
  put,
  trace;

  @override
  String toString() => name.toUpperCase();
}
