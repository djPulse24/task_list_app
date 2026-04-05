import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_todo_app/widgets/app_gate.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/todo_bloc.dart';
import 'config/app_strings.dart';
import 'config/app_theme.dart';
import 'repositories/todo_repository.dart';
import 'services/api_service.dart';
import 'services/cache_service.dart';
import 'services/connectivity_service.dart';

late TodoApiService _apiService;
late LocalCacheService _cacheService;
late ConnectivityService _connectivityService;
late TodoRepository _todoRepository;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _cacheService = LocalCacheService();
  await _cacheService.init();

  _apiService = TodoApiService();
  _connectivityService = ConnectivityService();
  _todoRepository = TodoRepository(
    apiService: _apiService,
    cacheService: _cacheService,
    connectivityService: _connectivityService,
  );

  runApp(
    MyApp(
      todoRepository: _todoRepository,
      connectivityService: _connectivityService,
    ),
  );
}

class MyApp extends StatelessWidget {
  final TodoRepository todoRepository;
  final ConnectivityService connectivityService;

  const MyApp({
    super.key,
    required this.todoRepository,
    required this.connectivityService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc()..add(const CheckAuthEvent()),
        ),
        BlocProvider<TodoBloc>(
          create: (_) => TodoBloc(
            repository: todoRepository,
            connectivityService: connectivityService,
          ),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AppGate(),
      ),
    );
  }
}
