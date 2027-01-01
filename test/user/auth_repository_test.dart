import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/repository/auth_repository.dart';

/// 받은 요청을 기록하고 정해진 응답을 돌려준다.
class FakeServerAdapter implements HttpClientAdapter {
  FakeServerAdapter(this.body);

  final Map<String, dynamic> body;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancelFuture) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  AuthRepository repository(FakeServerAdapter server) =>
      AuthRepository(Dio()..httpClientAdapter = server, baseUrl: 'https://api.test');

  for (final type in SocialLoginType.values) {
    test('${type.name} 토큰을 로그인 API 로 보내고 서버 토큰을 받는다', () async {
      final server = FakeServerAdapter({'accessToken': 'access', 'refreshToken': 'refresh'});

      final response = await repository(server).login(type.name, 'social-token');

      expect(server.request.method, 'POST');
      expect(server.request.uri.toString(), 'https://api.test/auth/login/${type.name}');
      expect(server.request.data, {'token': 'social-token'});
      expect((response.accessToken, response.refreshToken), ('access', 'refresh'));
    });
  }

  test('내정보 요청에는 토큰 자동 주입 헤더를 붙인다', () async {
    final server = FakeServerAdapter({'id': 1, 'name': '테스트', 'email': 'test@example.com', 'loginType': 'kakao'});

    final user = await repository(server).getMe();

    expect(server.request.uri.toString(), 'https://api.test/users/me');
    expect(server.request.headers['accessToken'], 'true');
    expect(user.loginType, SocialLoginType.kakao);
  });
}
