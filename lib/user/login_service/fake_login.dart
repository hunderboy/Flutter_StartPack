import 'package:flutter_start_pack/user/login_service/social_login_service.dart';
import 'package:flutter_start_pack/user/model/login_response.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/repository/auth_repository.dart';

/// 키와 서버가 없어도 로그인 후 화면을 개발할 수 있게 하는 가짜 로그인 (Env.useFakeLogin)
/// TODO: 실제 로그인을 연동하면 이 파일과 Env.useFakeLogin 을 삭제
class FakeSocialLoginService implements SocialLoginService {
  @override
  Future<String> getToken() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return 'fake-social-token';
  }
}

class FakeAuthRepository implements IAuthRepository {
  SocialLoginType _type = SocialLoginType.google;

  @override
  Future<LoginResponse> login(String type, String token) async {
    _type = SocialLoginType.values.byName(type);
    return const LoginResponse(accessToken: 'fake-access-token', refreshToken: 'fake-refresh-token');
  }

  @override
  Future<UserModel> getMe() async =>
      UserModel(id: 1, name: '홍길동', email: 'test@gmail.com', loginType: _type);
}
