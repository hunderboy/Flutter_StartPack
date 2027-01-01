import 'package:google_sign_in/google_sign_in.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';

/// 구글 로그인 : 서버에 idToken 을 보낸다.
class GoogleLoginService implements SocialLoginService {
  GoogleLoginService({GoogleSignIn? googleSignIn}) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  @override
  Future<String> getToken() async {
    // initialize 는 앱에서 한 번만 호출해야 한다. (iOS 의 clientId 는 Info.plist 의 GIDClientID)
    if (!_initialized) {
      await _googleSignIn.initialize(serverClientId: googleServerClientId);
      _initialized = true;
    }

    try {
      final account = await _googleSignIn.authenticate();
      return account.authentication.idToken ?? (throw const UnknownException('구글 idToken 이 없습니다'));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw const CancelledException();
      rethrow;
    }
  }
}
