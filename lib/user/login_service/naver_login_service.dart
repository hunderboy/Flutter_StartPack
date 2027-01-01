import 'package:flutter_naver_login/flutter_naver_login.dart';
import 'package:flutter_naver_login/interface/types/naver_login_status.dart';

import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';

/// 네이버 로그인 : 서버에 accessToken 을 보낸다.
/// 키는 네이티브 설정(AndroidManifest.xml / Info.plist)에서 읽는다.
class NaverLoginService implements SocialLoginService {
  /// iOS SDK(NidThirdPartyLogin 5.2)는 취소를 에러 문구로만 알려준다.
  static const _iosCancelMessage = 'User canceled the request.';

  @override
  Future<String> getToken() async {
    final result = await FlutterNaverLogin.logIn();

    // Android 는 취소하면 loggedOut 을 반환한다.
    if (result.status == NaverLoginStatus.loggedOut || result.errorMessage == _iosCancelMessage) {
      throw const CancelledException();
    }
    if (result.status == NaverLoginStatus.error) {
      throw UnknownException('네이버 로그인 실패: ${result.errorMessage}');
    }

    // Android 는 로그인 결과에 토큰이 없어 따로 조회한다.
    final token = (await FlutterNaverLogin.getCurrentAccessToken()).accessToken;
    if (token.isEmpty) throw const UnknownException('네이버 accessToken 이 없습니다');
    return token;
  }
}
