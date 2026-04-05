import '../config/app_strings.dart';

sealed class ApiError {
  final String message;
  final int? statusCode;
  final dynamic originalException;

  ApiError({
    required this.message,
    this.statusCode,
    this.originalException,
  });

  @override
  String toString() => message;
}

class NetworkError extends ApiError {
  NetworkError({super.originalException})
      : super(
    message: AppStrings.networkErrorMessage,
  );
}

class ServerError extends ApiError {
  ServerError({
    required int super.statusCode,
    String? message,
    super.originalException,
  }) : super(
    message: message ??
        '${AppStrings.serverErrorMessage}${AppStrings.colonFormat}$statusCode',
  );
}

class TimeoutError extends ApiError {
  TimeoutError({super.originalException})
      : super(
    message: AppStrings.timeoutErrorMessage,
  );
}

class UnknownError extends ApiError {
  UnknownError({
    String? message,
    super.originalException,
  }) : super(
    message: message ?? AppStrings.unknownErrorMessage,
  );
}

class ParsingError extends ApiError {
  ParsingError({
    String? message,
    super.originalException,
  }) : super(
    message: message ?? AppStrings.parsingErrorMessage,
  );
}