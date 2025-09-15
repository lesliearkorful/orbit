import 'dart:developer';

import 'package:postgres/postgres.dart';

import '../database/database_config.dart';

class DatabaseService {
  late Connection connection;

  Future<Connection?> initialize(String url, {bool useSSL = false}) async {
    final endpoint = DatabaseConfig.fromUrl(url, useSSL: useSSL).endpoint;
    log('Connecting to Postgres database...');
    return connection = await Connection.open(endpoint);
  }

  void registerEntities(String query) async {
    try {
      log('Creating entities...');
      await connection.execute(query);
      log('Tables created for entities');
    } catch (e) {
      log('$e');
    }
  }
}
