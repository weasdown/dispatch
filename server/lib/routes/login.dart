import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../config/constants.dart';
import '../model/json_response.dart';
import '../model/login/login.dart';
import 'api.dart';

class LoginApi extends Api {
  @override
  // TODO: implement endpoints
  List<Endpoint> get endpoints => [
    Endpoint(HttpMethod.post, '/', (Request request) async {
      log.info('In login / POST endpoint handler');

      final body = await request.readAsString();
      if (body.isEmpty) {
        return Response.badRequest(
          body: 'Request body with credentials must be provided',
          headers: Constants.contentTypeJSON,
        );
      }
      final loginRequest = LoginRequest.fromJson(json.decode(body));

      if (loginRequest.email == Constants.email &&
          loginRequest.password == Constants.password) {
        return JsonResponse.ok(
          LoginResponse(token: Constants.token, esr: Constants.esr),
        );
      }

      return Response.unauthorized('Invalid credentials');
    }),
  ];
}
