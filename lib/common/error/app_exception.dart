import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// 앱 전용 예외
///
/// Repository / Provider 에서 발생한 에러(DioException, SocketException 등)를
/// [AppException.from] 으로 변환하면 화면에서는 종류별로 같은 문구를 보여줄 수 있다.
///
///   try { ... } catch (e) {
///     showErrorSnackBar(context, e);                    // 스낵바로 보여주기
///     final msg = AppException.from(e).message;         // 문구만 필요할 때
///   }
sealed class AppException implements Exception {
  /// 서버가 내려준 에러 메세지 (응답 body 의 message). 없으면 null
  final String? serverMessage;

  /// HTTP 상태 코드 (응답을 받은 경우만)
  final int? statusCode;

  const AppException({this.serverMessage, this.statusCode});

  /// 어떤 에러든 AppException 으로 변환한다.
  factory AppException.from(Object error) {
    return switch (error) {
      AppException() => error,
      DioException() => _fromDio(error),
      SocketException() => const NetworkException(),
      TimeoutException() => const RequestTimeoutException(),
      _ => UnknownException(error),
    };
  }

  static AppException _fromDio(DioException e) {
    // 인터셉터 등에서 이미 AppException 을 담아 보낸 경우
    final inner = e.error;
    if (inner is AppException) return inner;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.cancel:
        return const CancelledException();
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return inner is SocketException ? const NetworkException() : UnknownException(inner ?? e);
      case DioExceptionType.badResponse:
        break;
    }

    final status = e.response?.statusCode;
    final message = _parseServerMessage(e.response?.data);

    return switch (status) {
      401 => UnauthorizedException(serverMessage: message),
      403 => ForbiddenException(serverMessage: message),
      404 => NotFoundException(serverMessage: message),
      final int s when s >= 500 => ServerException(statusCode: s, serverMessage: message),
      _ => BadRequestException(statusCode: status, serverMessage: message),
    };
  }

  /// 서버 응답에서 에러 메세지를 꺼낸다.
  /// TODO: 서버 에러 응답 스펙에 맞게 수정 (현재 : { "message": "..." } 또는 { "error": "..." })
  static String? _parseServerMessage(Object? data) {
    if (data is! Map) return null;
    final message = data['message'] ?? data['error'];
    return message is String && message.isNotEmpty ? message : null;
  }

  /// 화면에 보여줄 문구
  /// 서버 메세지를 그대로 보여줘도 되는 경우(400대 요청 오류)만 serverMessage 를 우선 사용한다.
  String get message => switch (this) {
    NetworkException() => '인터넷 연결을 확인해 주세요.',
    RequestTimeoutException() => '응답이 늦어지고 있어요. 잠시 후 다시 시도해 주세요.',
    BadRequestException() => serverMessage ?? '요청을 처리할 수 없어요.',
    UnauthorizedException() => '로그인이 만료됐어요. 다시 로그인해 주세요.',
    ForbiddenException() => serverMessage ?? '접근 권한이 없어요.',
    NotFoundException() => serverMessage ?? '요청한 정보를 찾을 수 없어요.',
    ServerException() => '서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.',
    CancelledException() || UnknownException() => '알 수 없는 오류가 발생했어요.',
  };

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, serverMessage: $serverMessage)';
}

/// 인터넷 연결 없음 / 서버에 연결할 수 없음
class NetworkException extends AppException {
  const NetworkException();
}

/// 연결 / 응답 시간 초과
class RequestTimeoutException extends AppException {
  const RequestTimeoutException();
}

/// 400, 409, 422 등 요청 오류
class BadRequestException extends AppException {
  const BadRequestException({super.statusCode, super.serverMessage});
}

/// 401 (토큰 재발급까지 실패한 경우 등)
class UnauthorizedException extends AppException {
  const UnauthorizedException({super.serverMessage}) : super(statusCode: 401);
}

/// 403
class ForbiddenException extends AppException {
  const ForbiddenException({super.serverMessage}) : super(statusCode: 403);
}

/// 404
class NotFoundException extends AppException {
  const NotFoundException({super.serverMessage}) : super(statusCode: 404);
}

/// 500 이상
class ServerException extends AppException {
  const ServerException({super.statusCode, super.serverMessage});
}

/// 요청 취소 (화면 이탈 등) → 보통 사용자에게 알리지 않는다
class CancelledException extends AppException {
  const CancelledException();
}

/// 그 밖의 에러 (파싱 실패 등)
class UnknownException extends AppException {
  final Object? cause;

  const UnknownException([this.cause]);

  @override
  String toString() => 'UnknownException($cause)';
}
