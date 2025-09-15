import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import 'database/database_service.dart';
import 'module/controller.dart';
import 'service/sl.dart';

class Orbit {
  Router router = Router();
  int port = 8080;
  String address = 'localhost';
  List<Controller> controllers = [];

  static Future<Connection?> initialize({
    String? databaseUrl,
    bool useSSL = false,
  }) async {
    try {
      setupServiceLocator();
      if (databaseUrl == null) return null;
      final conn = await sl
          .get<DatabaseService>()
          .initialize(databaseUrl, useSSL: useSSL);
      ;
      log('Database connected');
      return conn;
    } catch (e) {
      log('error: failed to connect to database\n$e');
      return null;
    }
  }

  static Future<Orbit> create({
    List<Controller> controllers = const [],
  }) async {
    final query = controllers.map((c) {
      return c.service.model.entity.dbQuery;
    }).join('\n');
    sl.get<DatabaseService>().registerEntities(query);

    final app = Orbit();
    app.controllers = controllers;
    app.controllers.forEach((c) {
      if ((c.prefix ?? '').isNotEmpty || c.prefix != '/') {
        log('Mounting ${c.runtimeType} on ${c.prefix}');
        if (!c.prefix!.endsWith('/')) c.prefix = '${c.prefix}/';
        app.router.mount(c.prefix!, c.handler);
      }
    });
    return app;
  }

  Middleware get _responseHandler {
    return createMiddleware(
      responseHandler: (res) async {
        final response = res.change(headers: {
          'content-type': 'application/json',
          'server': 'Orbit on Dart'
        });
        return response;
      },
    );
  }

  Future<HttpServer> serve({
    SecurityContext? securityContext,
    int? backlog,
    bool shared = false,
  }) async {
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(_responseHandler)
        .addHandler(router);
    return await shelf_io.serve(
      handler,
      address,
      port,
      securityContext: securityContext,
      backlog: backlog,
      shared: shared,
    )
      ..autoCompress = true;
  }
}
