import 'package:logging/logging.dart';
import 'package:shelf_router/shelf_router.dart';

abstract class Api {
  List<Endpoint> get endpoints;

  Logger get log => Logger(runtimeType.toString());

  void registerAllEndpoints() {
    endpoints.forEach(_registerEndpoint);
    log.info('Registered all endpoints.');
  }

  /// Registers an [endpoint] using the correct method on the API's [router].
  void _registerEndpoint(Endpoint endpoint) {
    switch (endpoint.method) {
      case HttpMethod.connect:
        _router.connect(endpoint.route, endpoint.handler);
      case HttpMethod.delete:
        _router.delete(endpoint.route, endpoint.handler);
      case HttpMethod.get:
        _router.get(endpoint.route, endpoint.handler);
      case HttpMethod.head:
        _router.head(endpoint.route, endpoint.handler);
      case HttpMethod.options:
        _router.options(endpoint.route, endpoint.handler);
      case HttpMethod.query:
        throw UnimplementedError(
          'The Router class does not yet support the QUERY method.',
        );
      case HttpMethod.patch:
        _router.patch(endpoint.route, endpoint.handler);
      case HttpMethod.post:
        _router.post(endpoint.route, endpoint.handler);
      case HttpMethod.put:
        _router.put(endpoint.route, endpoint.handler);
      case HttpMethod.trace:
        _router.trace(endpoint.route, endpoint.handler);
    }
    log.info(
      'Registered endpoint for ${endpoint.method.toString()} on ${endpoint.route}',
    );
  }

  final Router _router = Router();

  Router get router {
    registerAllEndpoints();
    return _router;
  }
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
