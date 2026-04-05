import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_constants.dart';
import '../config/app_strings.dart';
import '../models/todo_model.dart';
import 'log_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalException;

  ApiException(
      this.message, {
        this.statusCode,
        this.originalException,
      });

  @override
  String toString() =>
      '${AppStrings.tagApiService}${AppStrings.colonFormat}$message (${AppStrings.statusLabel}${AppStrings.colonFormat}$statusCode)';
}

class TodoApiService {
  static const String _baseUrl = AppConstants.baseUrl;
  static const Duration _timeout = AppConstants.requestTimeout;
  static const int _maxRetries = AppConstants.maxRetries;
  static const String _tag = AppStrings.tagApiService;

  final http.Client _client;

  TodoApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET /todos - Retrieve all todos
  Future<List<Todo>> getTodos({
    int? userId,
    int page = AppConstants.defaultPage,
    int pageSize = AppConstants.pageSize,
  }) async {
    try {
      LogService.info(
        '${AppStrings.fetchingTodos} - ${AppStrings.userId}${AppStrings.colonFormat}$userId, ${AppStrings.page}${AppStrings.colonFormat}$page',
        tag: _tag,
      );

      final queryParams = <String, String>{};
      if (userId != null) {
        queryParams[AppStrings.userId] = userId.toString();
      }
      queryParams[AppStrings.pageKey] = page.toString();
      queryParams[AppStrings.limitKey] = pageSize.toString();

      final uri = Uri.parse('$_baseUrl${AppStrings.todosEndpoint}')
          .replace(queryParameters: queryParams);

      LogService.debug('${AppStrings.requestUri}: $uri', tag: _tag);

      final response = await _retryRequest(
            () => _client.get(
          uri,
          headers: {
            AppStrings.acceptHeader: AppStrings.applicationJson,
            AppStrings.contentTypeHeader: AppStrings.applicationJson,
          },
        ),
      );

      LogService.debug(
        '${AppStrings.statusCode}${AppStrings.colonFormat}${response.statusCode}',
        tag: _tag,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final todos = data.map((json) => Todo.fromJson(json)).toList();

        final limitedTodos = todos.take(20).toList();

        LogService.info(
          '${AppStrings.successfullyFetchedTodos} - ${AppStrings.totalLabel}${AppStrings.colonFormat}${limitedTodos.length}',
          tag: _tag,
        );
        return limitedTodos;
      } else if (response.statusCode == 404) {
        LogService.warning(AppStrings.noTodosFound, tag: _tag);
        return [];
      } else {
        throw ApiException(
          AppStrings.failedToLoadTodos,
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      LogService.error(
        AppStrings.failedToFetchTodos,
        tag: _tag,
        exception: e,
      );
      throw ApiException(
        '${AppStrings.networkError}${AppStrings.colonFormat}${e.toString()}',
        originalException: e,
      );
    }
  }

  /// POST /todos - Create a new todo
  Future<Todo> createTodo({
    required String title,
    required int userId,
  }) async {
    try {
      LogService.info(
        '${AppStrings.creatingTodo} - ${AppStrings.userId}${AppStrings.colonFormat}$userId, ${AppStrings.titleKey}${AppStrings.colonFormat}$title',
        tag: _tag,
      );

      final body = json.encode({
        AppStrings.titleKey: title,
        AppStrings.userId: userId,
        AppStrings.completedKey: false,
      });

      LogService.debug('${AppStrings.requestBody}: $body', tag: _tag);

      final response = await _retryRequest(
            () => _client.post(
          Uri.parse('$_baseUrl${AppStrings.todosEndpoint}'),
          headers: {
            AppStrings.acceptHeader: AppStrings.applicationJson,
            AppStrings.contentTypeHeader: AppStrings.applicationJson,
          },
          body: body,
        ),
      );

      LogService.debug(
        '${AppStrings.statusCode}${AppStrings.colonFormat}${response.statusCode}',
        tag: _tag,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final todo = Todo.fromJson(json.decode(response.body));
        LogService.info(
          '${AppStrings.successfullyCreatedTodo} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
          tag: _tag,
        );
        return todo;
      } else {
        throw ApiException(
          AppStrings.failedToCreateTodo,
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      LogService.error(
        AppStrings.failedToCreateTodo,
        tag: _tag,
        exception: e,
      );
      throw ApiException(
        '${AppStrings.networkError}${AppStrings.colonFormat}${e.toString()}',
        originalException: e,
      );
    }
  }

  /// PATCH /todos/{id} - Update a todo
  Future<Todo> updateTodo(Todo todo) async {
    try {
      LogService.info(
        '${AppStrings.updatingTodo} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
        tag: _tag,
      );

      if (todo.id > 200) {
        LogService.debug(
          'Skipping API update for locally created todo - id: ${todo.id}',
          tag: _tag,
        );
        LogService.info(
          'Todo updated locally - id: ${todo.id}',
          tag: _tag,
        );
        return todo;
      }

      final body = json.encode({
        AppStrings.completedKey: todo.completed,
        AppStrings.titleKey: todo.title,
      });

      LogService.debug('${AppStrings.requestBody}: $body', tag: _tag);

      final response = await _retryRequest(
            () => _client.patch(
          Uri.parse('$_baseUrl${AppStrings.todosEndpoint}/${todo.id}'),
          headers: {
            AppStrings.acceptHeader: AppStrings.applicationJson,
            AppStrings.contentTypeHeader: AppStrings.applicationJson,
          },
          body: body,
        ),
      );

      LogService.debug(
        '${AppStrings.statusCode}${AppStrings.colonFormat}${response.statusCode}',
        tag: _tag,
      );

      if (response.statusCode == 200) {
        final updatedTodo = Todo.fromJson(json.decode(response.body));
        LogService.info(
          '${AppStrings.successfullyUpdatedTodo} - ${AppStrings.id}${AppStrings.colonFormat}${todo.id}',
          tag: _tag,
        );
        return updatedTodo;
      } else {
        throw ApiException(
          AppStrings.failedToUpdateTodo,
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      LogService.error(
        AppStrings.failedToUpdateTodo,
        tag: _tag,
        exception: e,
      );
      throw ApiException(
        '${AppStrings.networkError}${AppStrings.colonFormat}${e.toString()}',
        originalException: e,
      );
    }
  }

  /// DELETE /todos/{id} - Delete a todo
  Future<void> deleteTodo(int id) async {
    try {
      LogService.info(
        '${AppStrings.deletingTodo} - ${AppStrings.id}${AppStrings.colonFormat}$id',
        tag: _tag,
      );

      if (id > 200) {
        LogService.debug(
          'Skipping API delete for locally created todo - id: $id',
          tag: _tag,
        );
        LogService.info(
          'Todo deleted locally - id: $id',
          tag: _tag,
        );
        return;
      }

      final response = await _retryRequest(
            () => _client.delete(
          Uri.parse('$_baseUrl${AppStrings.todosEndpoint}/$id'),
          headers: {
            AppStrings.acceptHeader: AppStrings.applicationJson,
            AppStrings.contentTypeHeader: AppStrings.applicationJson,
          },
        ),
      );

      LogService.debug(
        '${AppStrings.statusCode}${AppStrings.colonFormat}${response.statusCode}',
        tag: _tag,
      );

      if (response.statusCode == 200) {
        LogService.info(
          '${AppStrings.successfullyDeletedTodo} - ${AppStrings.id}${AppStrings.colonFormat}$id',
          tag: _tag,
        );
      } else if (response.statusCode == 404) {
        LogService.warning('Todo not found for deletion', tag: _tag);
        throw ApiException(
          'Todo not found',
          statusCode: response.statusCode,
        );
      } else {
        throw ApiException(
          AppStrings.failedToDeleteTodo,
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      LogService.error(
        AppStrings.failedToDeleteTodo,
        tag: _tag,
        exception: e,
      );
      throw ApiException(
        '${AppStrings.networkError}${AppStrings.colonFormat}${e.toString()}',
        originalException: e,
      );
    }
  }

  /// Retry logic with exponential backoff
  Future<http.Response> _retryRequest(
      Future<http.Response> Function() request, {
        int maxRetries = _maxRetries,
      }) async {
    int retryCount = 0;
    late http.Response response;
    late Exception lastException;

    while (retryCount < maxRetries) {
      try {
        response = await request().timeout(_timeout);

        if (response.statusCode >= 500) {
          throw HttpException('Server error: ${response.statusCode}');
        }

        return response;
      } on TimeoutException catch (e) {
        lastException = e;
        retryCount++;

        if (retryCount < maxRetries) {
          final delaySeconds = 1 << (retryCount - 1);
          LogService.warning(
            '${AppStrings.requestFailed} (${AppStrings.attempt} $retryCount/$maxRetries), ${AppStrings.retryingIn} $delaySeconds${AppStrings.seconds}',
            tag: _tag,
          );
          await Future.delayed(Duration(seconds: delaySeconds));
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        retryCount++;

        if (e is http.ClientException) {
          throw lastException;
        }

        if (retryCount < maxRetries) {
          final delaySeconds = 1 << (retryCount - 1);
          LogService.warning(
            '${AppStrings.requestFailed} (${AppStrings.attempt} $retryCount/$maxRetries), ${AppStrings.retryingIn} $delaySeconds${AppStrings.seconds}',
            tag: _tag,
            exception: e,
          );
          await Future.delayed(Duration(seconds: delaySeconds));
        }
      }
    }

    LogService.error(
      'Max retries ($maxRetries) exceeded',
      tag: _tag,
      exception: lastException,
    );
    throw lastException;
  }

  void dispose() {
    LogService.info(AppStrings.disposingApiService, tag: _tag);
    _client.close();
  }
}