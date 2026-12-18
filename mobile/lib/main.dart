import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'config.dart';
import 'data/api_client.dart';
import 'data/api_repository.dart';
import 'data/creator_repository.dart';
import 'data/mock_repository.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final CreatorRepository repository = kUseMockBackend
      ? MockCreatorRepository()
      : ApiCreatorRepository(ApiClient());

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(repository)..bootstrap(),
      child: const WeCollabCreatorApp(),
    ),
  );
}
