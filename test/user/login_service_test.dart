import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/user/login_service/apple_login_service.dart';
import 'package:flutter_start_pack/user/login_service/google_login_service.dart';
import 'package:flutter_start_pack/user/login_service/kakao_login_service.dart';
import 'package:flutter_start_pack/user/login_service/naver_login_service.dart';

class FakeGoogleSignIn extends Fake implements GoogleSignIn {
  FakeGoogleSignIn({this.idToken, this.error, this.initializeFailures = 0});

  final String? idToken;
  final Object? error;
  int initializeFailures;
  int initializeCount = 0;

  @override
  Future<void> initialize({String? clientId, String? serverClientId, String? nonce, String? hostedDomain}) async {
    initializeCount++;
    if (initializeFailures-- > 0) throw Exception('초기화 실패');
  }

  @override
  Future<GoogleSignInAccount> authenticate({List<String> scopeHint = const []}) async =>
      error == null ? FakeGoogleAccount(idToken) : throw error!;
}

class FakeGoogleAccount extends Fake implements GoogleSignInAccount {
  FakeGoogleAccount(this.idToken);

  final String? idToken;

  @override
  GoogleSignInAuthentication get authentication => GoogleSignInAuthentication(idToken: idToken);
}

class FakeKakaoUserApi extends Fake implements UserApi {
  FakeKakaoUserApi({this.talkError, this.accountError});

  final Object? talkError;
  final Object? accountError;
  final calls = <String>[];

  OAuthToken _result(String name, Object? error) {
    calls.add(name);
    if (error != null) throw error;
    return OAuthToken('$name-token', DateTime(2030), null, null, null);
  }

  @override
  Future<OAuthToken> loginWithKakaoTalk({
    List<String>? channelPublicIds,
    List<String>? serviceTerms,
    String? nonce,
  }) async => _result('talk', talkError);

  @override
  Future<OAuthToken> loginWithKakaoAccount({
    List<Prompt>? prompts,
    String? loginHint,
    List<String>? channelPublicIds,
    List<String>? serviceTerms,
    String? nonce,
  }) async => _result('account', accountError);
}

/// 네이티브 SDK 의 응답을 흉내 내어, 플랫폼마다 다른 취소 신호가 CancelledException 으로 통일되는지 확인한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final throwsCancelled = throwsA(isA<CancelledException>());

  void mockChannel(String name, Map<String, Object? Function()> handlers) {
    final channel = MethodChannel(name);
    messenger.setMockMethodCallHandler(channel, (call) async => handlers[call.method]?.call());
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  group('GoogleLoginService', () {
    test('idToken 을 반환하고, 초기화는 한 번만 한다', () async {
      final google = FakeGoogleSignIn(idToken: 'id-token');
      final service = GoogleLoginService(googleSignIn: google);

      expect(await service.getToken(), 'id-token');
      expect(await service.getToken(), 'id-token');
      expect(google.initializeCount, 1);
    });

    test('초기화에 실패하면 다음 시도에서 다시 초기화한다', () async {
      final service = GoogleLoginService(googleSignIn: FakeGoogleSignIn(idToken: 'id-token', initializeFailures: 1));

      await expectLater(service.getToken(), throwsException);
      expect(await service.getToken(), 'id-token');
    });

    test('계정 선택을 취소하면 취소 예외를 던진다', () async {
      final google = FakeGoogleSignIn(error: const GoogleSignInException(code: GoogleSignInExceptionCode.canceled));

      await expectLater(GoogleLoginService(googleSignIn: google).getToken(), throwsCancelled);
    });

    test('취소가 아닌 오류는 그대로 전달한다', () async {
      final google = FakeGoogleSignIn(
        error: const GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError),
      );

      await expectLater(GoogleLoginService(googleSignIn: google).getToken(), throwsA(isA<GoogleSignInException>()));
    });

    test('idToken 이 없으면 실패한다', () async {
      await expectLater(GoogleLoginService(googleSignIn: FakeGoogleSignIn()).getToken(), throwsA(isA<UnknownException>()));
    });
  });

  group('AppleLoginService', () {
    void mockApple(Object? Function() onRequest) =>
        mockChannel('com.aboutyou.dart_packages.sign_in_with_apple', {'performAuthorizationRequest': onRequest});

    Map<String, Object?> credential(String? identityToken) => {
      'type': 'appleid',
      'userIdentifier': 'user',
      'authorizationCode': 'code',
      'identityToken': identityToken,
    };

    test('identityToken 을 반환한다', () async {
      mockApple(() => credential('identity-token'));

      expect(await AppleLoginService().getToken(), 'identity-token');
    });

    test('로그인 창을 닫으면 취소 예외를 던진다', () async {
      mockApple(() => throw PlatformException(code: 'authorization-error/canceled'));

      await expectLater(AppleLoginService().getToken(), throwsCancelled);
    });

    test('취소가 아닌 오류는 그대로 전달한다', () async {
      mockApple(() => throw PlatformException(code: 'authorization-error/failed'));

      await expectLater(AppleLoginService().getToken(), throwsA(isNot(isA<CancelledException>())));
    });

    test('identityToken 이 없으면 실패한다', () async {
      mockApple(() => credential(null));

      await expectLater(AppleLoginService().getToken(), throwsA(isA<UnknownException>()));
    });
  });

  group('KakaoLoginService', () {
    /// 카카오 SDK 초기화를 건너뛰고 카카오톡 설치 여부만 정한다.
    KakaoLoginService service(FakeKakaoUserApi api, {required bool talkInstalled}) => KakaoLoginService(
      userApi: api,
      initialize: () async {},
      isTalkInstalled: () async => talkInstalled,
    );

    final cancelSignals = {
      '로그인 창을 닫으면': PlatformException(code: 'CANCELED'),
      '동의 화면에서 취소하면': KakaoAuthException(AuthErrorCause.accessDenied, null),
    };

    test('카카오톡이 있으면 카카오톡으로, 없으면 카카오계정으로 로그인한다', () async {
      expect(await service(FakeKakaoUserApi(), talkInstalled: true).getToken(), 'talk-token');
      expect(await service(FakeKakaoUserApi(), talkInstalled: false).getToken(), 'account-token');
    });

    test('카카오톡 로그인이 실패하면(카카오톡 미로그인 등) 카카오계정으로 다시 시도한다', () async {
      final api = FakeKakaoUserApi(talkError: PlatformException(code: 'ERROR'));

      expect(await service(api, talkInstalled: true).getToken(), 'account-token');
      expect(api.calls, ['talk', 'account']);
    });

    for (final MapEntry(key: name, value: error) in cancelSignals.entries) {
      test('카카오톡: $name 카카오계정으로 넘어가지 않고 취소 예외를 던진다', () async {
        final api = FakeKakaoUserApi(talkError: error);

        await expectLater(service(api, talkInstalled: true).getToken(), throwsCancelled);
        expect(api.calls, ['talk']);
      });

      test('카카오계정: $name 취소 예외를 던진다', () async {
        final api = FakeKakaoUserApi(accountError: error);

        await expectLater(service(api, talkInstalled: false).getToken(), throwsCancelled);
      });
    }

    test('취소가 아닌 오류는 그대로 전달한다', () async {
      final api = FakeKakaoUserApi(accountError: PlatformException(code: 'ERROR'));

      await expectLater(service(api, talkInstalled: false).getToken(), throwsA(isA<PlatformException>()));
    });
  });

  group('NaverLoginService', () {
    void mockNaver(Map<String, Object?> login, {String? accessToken}) => mockChannel('flutter_naver_login', {
      'logIn': () => login,
      'getCurrentAccessToken': () => {
        'status': 'loggedin',
        'accessToken': accessToken == null ? null : {'accessToken': accessToken},
      },
    });

    test('accessToken 을 반환한다', () async {
      mockNaver({'status': 'loggedin'}, accessToken: 'naver-token');

      expect(await NaverLoginService().getToken(), 'naver-token');
    });

    // Android 는 loggedOut 상태로, iOS 는 에러 문구로 취소를 알려준다
    for (final (platform, result) in [
      ('Android', {'status': 'loggedout'}),
      ('iOS', {'status': 'error', 'errorMessage': 'User canceled the request.'}),
    ]) {
      test('$platform: 로그인 창을 닫으면 취소 예외를 던진다', () async {
        mockNaver(result);

        await expectLater(NaverLoginService().getToken(), throwsCancelled);
      });
    }

    test('취소가 아닌 오류는 원인 문구와 함께 실패한다', () async {
      mockNaver({'status': 'error', 'errorMessage': 'Network error.'});

      await expectLater(
        NaverLoginService().getToken(),
        throwsA(isA<UnknownException>().having((e) => '${e.cause}', 'cause', contains('Network error.'))),
      );
    });

    test('accessToken 이 없으면 실패한다', () async {
      mockNaver({'status': 'loggedin'});

      await expectLater(NaverLoginService().getToken(), throwsA(isA<UnknownException>()));
    });
  });
}
