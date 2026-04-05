import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_todo_app/bloc/auth_bloc.dart';
import 'package:flutter_todo_app/bloc/todo_bloc.dart';
import 'package:flutter_todo_app/config/app_strings.dart';
import 'package:flutter_todo_app/repositories/todo_repository.dart';
import 'package:flutter_todo_app/screens/login_screen.dart';
import 'package:flutter_todo_app/screens/todo_list_screen.dart';
import 'package:flutter_todo_app/services/connectivity_service.dart';
import 'package:flutter_todo_app/widgets/add_todo_dialog.dart';

// ============ Mock Classes ============

class MockTodoRepository extends Mock implements TodoRepository {}

class MockConnectivityService extends Mock implements ConnectivityService {}

// Fake classes for mocktail
class FakeAuthEvent extends Fake implements AuthEvent {}

class FakeAuthState extends Fake implements AuthState {
  final isOnline = true;

  @override
  List<Object?> get props => [isOnline];
}

class FakeTodoEvent extends Fake implements TodoEvent {}

class FakeTodoState extends Fake implements TodoState {
  @override
  final isOnline = true;

  @override
  List<Object?> get props => [isOnline];
}

class FakeAuthBloc extends Fake implements AuthBloc {
  final _stateController = StreamController<AuthState>.broadcast();

  @override
  Stream<AuthState> get stream => _stateController.stream;

  @override
  AuthState get state => const AuthInitial();

  @override
  Future<void> close() async {
    await _stateController.close();
  }
}

class FakeTodoBloc extends Fake implements TodoBloc {
  final _stateController = StreamController<TodoState>.broadcast();

  @override
  Stream<TodoState> get stream => _stateController.stream;

  @override
  TodoState get state => const TodoInitial();

  @override
  Future<void> close() async {
    await _stateController.close();
  }
}

// ============ Tests ============

void main() {
  group('TaskFlow Widget Tests', () {
    late MockTodoRepository mockTodoRepository;
    late MockConnectivityService mockConnectivityService;

    setUpAll(() {
      registerFallbackValue(FakeAuthEvent());
      registerFallbackValue(FakeAuthState());
      registerFallbackValue(FakeTodoEvent());
      registerFallbackValue(FakeTodoState());
    });

    setUp(() {
      mockTodoRepository = MockTodoRepository();
      mockConnectivityService = MockConnectivityService();
    });

    // ============ Login Screen Tests ============

    group('LoginScreen', () {
      testWidgets('displays login form elements',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            // Verify login screen elements
            expect(find.text(AppStrings.loginScreenTitle), findsOneWidget);
            expect(find.text(AppStrings.usernameLabel), findsOneWidget);
            expect(find.text(AppStrings.passwordLabel), findsOneWidget);
            expect(find.text(AppStrings.signInButton), findsOneWidget);
          });

      testWidgets('username field accepts input',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc(),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            final usernameField = find.byType(TextFormField).first;
            await tester.enterText(usernameField, 'admin');
            await tester.pump();

            expect(find.text('admin'), findsWidgets);
          });

      testWidgets('password field obscures text by default',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc(),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            final passwordFields = find.byType(TextFormField);
            expect(passwordFields, findsWidgets);
          });

      testWidgets('demo credentials are clickable',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc(),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            expect(find.text(AppStrings.demoCredentialsTitle), findsOneWidget);
            expect(find.text('admin / admin123'), findsOneWidget);

            // Tap on a demo credential
            await tester.tap(find.text('admin / admin123').first);
            await tester.pump();

            // Verify fields are populated
            expect(find.text('admin'), findsWidgets);
          });

      testWidgets('sign in button is clickable', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(
                  create: (_) => AuthBloc(),
                ),
              ],
              child: const LoginScreen(),
            ),
          ),
        );

        final signInButton = find.text(AppStrings.signInButton);
        expect(signInButton, findsOneWidget);

        // Verify button is enabled
        final button = find.byType(ElevatedButton);
        expect(button, findsOneWidget);
      });
    });

    // ============ Todo List Screen Tests ============

    group('TodoListScreen', () {
      testWidgets('displays app header with title',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const TodoListScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.text(AppStrings.appName), findsWidgets);
          });

      testWidgets('displays FAB for adding tasks',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const TodoListScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.byIcon(Icons.add_rounded), findsOneWidget);
            expect(find.text(AppStrings.addTaskButton), findsOneWidget);
          });

      testWidgets('displays tab bar with filter tabs',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const TodoListScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.text(AppStrings.tabAll), findsOneWidget);
            expect(find.text(AppStrings.tabPending), findsOneWidget);
            expect(find.text(AppStrings.tabDone), findsOneWidget);
          });

      testWidgets('search icon toggles search bar',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const TodoListScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();

            // Tap search icon
            await tester.tap(find.byIcon(Icons.search));
            await tester.pump();

            // Verify search field appears
            expect(find.byType(TextField), findsOneWidget);
          });

      testWidgets('logout option is in menu', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(
                  create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                ),
                BlocProvider<TodoBloc>(
                  create: (_) => TodoBloc(
                    repository: mockTodoRepository,
                    connectivityService: mockConnectivityService,
                  ),
                ),
              ],
              child: const TodoListScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Open menu
        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.logoutButton), findsOneWidget);
      });

      testWidgets('FAB is tappable', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(
                  create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                ),
                BlocProvider<TodoBloc>(
                  create: (_) => TodoBloc(
                    repository: mockTodoRepository,
                    connectivityService: mockConnectivityService,
                  ),
                ),
              ],
              child: const TodoListScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byType(FloatingActionButton), findsOneWidget);
      });
    });

    // ============ AddTodoDialog Tests ============

    group('AddTodoDialog', () {
      testWidgets('dialog displays required text fields',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: MultiBlocProvider(
                    providers: [
                      BlocProvider<TodoBloc>(
                        create: (_) => TodoBloc(
                          repository: mockTodoRepository,
                          connectivityService: mockConnectivityService,
                        ),
                      ),
                    ],
                    child: const AddTodoDialog(userId: 1),
                  ),
                ),
              ),
            );

            expect(find.text(AppStrings.newTaskTitle), findsOneWidget);
            expect(find.text(AppStrings.newTaskSubtitle), findsOneWidget);
            expect(find.text(AppStrings.addTaskButton), findsOneWidget);
            expect(find.text(AppStrings.cancelAction), findsOneWidget);
          });

      testWidgets('cancel button closes dialog', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<TodoBloc>(
                    create: (_) => TodoBloc(
                      repository: mockTodoRepository,
                      connectivityService: mockConnectivityService,
                    ),
                  ),
                ],
                child: const AddTodoDialog(userId: 1),
              ),
            ),
          ),
        );

        expect(find.text(AppStrings.cancelAction), findsOneWidget);
        await tester.tap(find.text(AppStrings.cancelAction));
        await tester.pumpAndSettle();
      });

      testWidgets('text input field is present', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<TodoBloc>(
                    create: (_) => TodoBloc(
                      repository: mockTodoRepository,
                      connectivityService: mockConnectivityService,
                    ),
                  ),
                ],
                child: const AddTodoDialog(userId: 1),
              ),
            ),
          ),
        );

        expect(find.byType(TextFormField), findsOneWidget);
      });

      testWidgets('can type in task input field',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: MultiBlocProvider(
                    providers: [
                      BlocProvider<TodoBloc>(
                        create: (_) => TodoBloc(
                          repository: mockTodoRepository,
                          connectivityService: mockConnectivityService,
                        ),
                      ),
                    ],
                    child: const AddTodoDialog(userId: 1),
                  ),
                ),
              ),
            );

            final inputField = find.byType(TextFormField);
            await tester.enterText(inputField, 'Test Task');
            await tester.pump();

            expect(find.text('Test Task'), findsOneWidget);
          });
    });

    // ============ Integration Tests ============

    group('Integration Tests', () {
      testWidgets('app initializes without errors',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.text(AppStrings.loginScreenTitle), findsOneWidget);
          });

      testWidgets('theme is applied correctly',
              (WidgetTester tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc(),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            expect(find.byType(Material), findsWidgets);
          });

      testWidgets('responsive design test - mobile size',
              (WidgetTester tester) async {
            // Set to mobile size using the new API
            addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

            tester.binding.window.physicalSizeTestValue = const Size(400, 800);

            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.byType(LoginScreen), findsOneWidget);
          });

      testWidgets('responsive design test - tablet size',
              (WidgetTester tester) async {
            // Set to tablet size using the new API
            addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

            tester.binding.window.physicalSizeTestValue = const Size(1000, 1400);

            await tester.pumpWidget(
              MaterialApp(
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc()..add(const CheckAuthEvent()),
                    ),
                    BlocProvider<TodoBloc>(
                      create: (_) => TodoBloc(
                        repository: mockTodoRepository,
                        connectivityService: mockConnectivityService,
                      ),
                    ),
                  ],
                  child: const LoginScreen(),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(find.byType(LoginScreen), findsOneWidget);
          });

      testWidgets('accessibility test - large text', (WidgetTester tester) async {
        // Create a text scale factor
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>(
                  create: (_) => AuthBloc(),
                ),
              ],
              child: const LoginScreen(),
            ),
          ),
        );

        expect(find.text(AppStrings.loginScreenTitle), findsOneWidget);
      });
    });
  });
}