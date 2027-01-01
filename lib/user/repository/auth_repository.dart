import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/retrofit.dart';

import 'package:flutter_start_pack/user/model/login_response.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';

part 'auth_repository.g.dart';

/// 서버 로그인 / 내정보 요청
abstract interface class IAuthRepository {
  /// 플랫폼 토큰([token])을 서버에 보내 서비스 토큰을 받는다.
  /// [type] : SocialLoginType 의 name (google / apple / kakao / naver)
  Future<LoginResponse> login(String type, String token);

  Future<UserModel> getMe();
}

/// 서버 API 로 로그인하는 Repository
/// TODO: 서버 스펙에 맞게 경로 / 파라미터 / 응답 형식 수정
@RestApi()
abstract class AuthRepository implements IAuthRepository {
  factory AuthRepository(Dio dio, {String? baseUrl}) = _AuthRepository;

  @override
  @POST('/auth/login/{type}')
  Future<LoginResponse> login(@Path() String type, @Field() String token);

  @override
  @GET('/users/me')
  @Headers({'accessToken': 'true'})
  Future<UserModel> getMe();
}
