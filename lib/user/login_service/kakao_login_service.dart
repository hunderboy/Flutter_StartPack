import 'package:flutter/services.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';

/// 카카오 로그인 : 서버에 accessToken 을 보낸다.
class KakaoLoginService implements SocialLoginService {
  KakaoLoginService({
    this._userApi,
    Future<void> Function()? initialize,
    Future<bool> Function()? isTalkInstalled,
  }) : _initialize = initialize ?? (() => KakaoSdk.init(nativeAppKey: kakaoNativeAppKey)),
       _isTalkInstalled = isTalkInstalled ?? isKakaoTalkInstalled;

  final UserApi? _userApi;
  final Future<void> Function() _initialize;
  final Future<bool> Function() _isTalkInstalled;

  @override
  Future<String> getToken() async {
    try {
      await _initialize();
      return (await _login(_userApi ?? UserApi.instance)).accessToken;
    } catch (e) {
      if (_isCancelled(e)) throw const CancelledException();
      rethrow;
    }
  }

  Future<OAuthToken> _login(UserApi api) async {
    if (await _isTalkInstalled()) {
      try {
        return await api.loginWithKakaoTalk();
      } catch (e) {
        // 카카오톡에 로그인되어 있지 않은 경우 등은 카카오계정으로 다시 시도한다.
        if (_isCancelled(e)) rethrow;
      }
    }
    return api.loginWithKakaoAccount();
  }

  /// 로그인 창을 닫은 경우(CANCELED)와 동의 화면에서 취소한 경우(accessDenied)
  bool _isCancelled(Object error) =>
      (error is PlatformException && error.code == 'CANCELED') ||
      (error is KakaoAuthException && error.error == AuthErrorCause.accessDenied);
}
