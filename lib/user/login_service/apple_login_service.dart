import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';

/// 애플 로그인 : 서버에 identityToken 을 보낸다.
/// 이름과 이메일은 처음 로그인할 때만 내려오므로, 필요하면 credential 에서 꺼내 서버에 함께 보낸다.
class AppleLoginService implements SocialLoginService {
  @override
  Future<String> getToken() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        // Android 는 웹으로 로그인하므로 필수 (iOS 에서는 쓰지 않는다)
        webAuthenticationOptions: WebAuthenticationOptions(
          clientId: appleServiceId,
          redirectUri: Uri.parse('$serverIP$appleRedirectPath'),
        ),
      );
      return credential.identityToken ?? (throw const UnknownException('애플 identityToken 이 없습니다'));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) throw const CancelledException();
      rethrow;
    }
  }
}
