import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/common/storage/secure_storage.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/provider/social_login_provider.dart';

/// 유저 상태를 관리하는 authStateProvider (UserModelBase? 상태 관리)
///   null             : 로그아웃 상태
///   UserModelLoading : 계정정보 가져오는 중 (Splash / 로그인 진행 중)
///   UserModelError   : 계정정보 가져오는데 에러 발생
///   UserModel        : 로그인 완료
///
/// RouterGuardProvider 가 이 상태를 감시하여 화면을 자동으로 전환한다.
/// (화면에서 직접 context.go 하지 않고, 상태만 변경하면 된다.)
final authStateProvider = NotifierProvider<AuthStateNotifier, UserModelBase?>(AuthStateNotifier.new);

class AuthStateNotifier extends Notifier<UserModelBase?> {
  late FlutterSecureStorage _storage;

  @override
  UserModelBase? build() {
    _storage = ref.watch(secureStorageProvider);
    getMe();
    return UserModelLoading();
  }

  /// 내정보 요청 (앱 진입 시) ---------------------------------------------------------
  Future<void> getMe() async {
    final operationRef = ref;
    await Future.delayed(splashDuration); // Splash 화면 3초 보여주기
    if (!operationRef.mounted) return;

    // TODO: 자동 로그인이 필요하면 아래 주석을 해제하고 서버에 내정보 요청
    // (네트워크 오류로 실패했을 때는 토큰을 지우지 않아야 다음 실행 때 다시 자동 로그인된다)
    // final accessToken = await _storage.read(key: ACCESS_TOKEN_KEY);
    // if (accessToken != null) {
    //   state = await ref.read(authRepositoryProvider).getMe();
    //   return;
    // }

    state = null; // 로그인 정보 없음 → 로그인 화면으로 이동
  }

  /// 소셜 로그인 (구글 / 애플 / 카카오 / 네이버 공통) ------------------------------------
  /// 플랫폼마다 다른 토큰 획득은 SocialLoginService 가 맡고, 이후 과정은 모두 같다.
  Future<bool> socialLogin(SocialLoginType type) async {
    final operationRef = ref;
    final repository = ref.read(authRepositoryProvider);
    try {
      state = UserModelLoading();

      // 1. 소셜 플랫폼 로그인
      final socialToken = await ref.read(socialLoginServiceProvider(type)).getToken();
      if (!operationRef.mounted) return false;

      // 2. 서버 로그인
      final tokens = await repository.login(type.name, socialToken);
      if (!operationRef.mounted) return false;

      // 3. 토큰 저장 후 내정보 요청
      final UserModel user;
      try {
        await _storage.write(key: ACCESS_TOKEN_KEY, value: tokens.accessToken);
        await _storage.write(key: REFRESH_TOKEN_KEY, value: tokens.refreshToken);
        user = await repository.getMe();
      } catch (_) {
        await _deleteTokens(); // 실패한 로그인의 토큰을 남기지 않는다
        rethrow;
      }
      if (!operationRef.mounted) return false;

      state = user; // → Lobby 화면으로 이동
      return true;
    } on CancelledException {
      if (operationRef.mounted) state = null; // 취소는 실패가 아니므로 에러 없이 로그아웃 상태로 돌아간다
      return false;
    } catch (error, stack) {
      if (kDebugMode) debugPrint('${type.name} 로그인 실패 : $error\n$stack');
      if (operationRef.mounted) state = UserModelError(message: '${type.name} 로그인 실패: $error');
      return false;
    }
  }

  /// 로그아웃 -----------------------------------------------------------------------
  Future<void> logout() async {
    state = null; // → 로그인 화면으로 이동
    await _deleteTokens();
  }

  Future<void> _deleteTokens() =>
      Future.wait([_storage.delete(key: ACCESS_TOKEN_KEY), _storage.delete(key: REFRESH_TOKEN_KEY)]);
}
