import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'database/app_database.dart';
import 'database/database_provider.dart';
import 'features/auth/auth_provider.dart';
import 'features/affected_person/request_provider.dart';
import 'services/api_service.dart';
import 'services/sync_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiService = ApiService(baseUrl: 'http://10.193.88.65:8000');
  final database = DatabaseProvider.instance;
  final syncService = SyncService(database: database, apiService: apiService);
  syncService.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => RequestProvider(apiService: apiService, database: database)),
      ],
      child: const ReliefConnectApp(),
    ),
  );
}
