import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/error/app_exception.dart';
import 'package:flutter_start_pack/common/theme/app_theme.dart';
import 'package:flutter_start_pack/l10n/l10n.dart';
import 'package:flutter_start_pack/user/login_service/apple_login_service.dart';
import 'package:flutter_start_pack/user/login_service/google_login_service.dart';
import 'package:flutter_start_pack/user/login_service/kakao_login_service.dart';
import 'package:flutter_start_pack/user/login_service/naver_login_service.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';
import 'package:flutter_start_pack/user/model/login_response.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/provider/auth_state_provider.dart';
import 'package:flutter_start_pack/user/provider/social_login_provider.dart';
import 'package:flutter_start_pack/user/repository/auth_repository.dart';
import 'package:flutter_start_pack/user/view/social_login_screen.dart';

/// Splash 대기(getMe) 없이 로그아웃 상태로 시작하는 Notifier
class LoggedOutAuthStateNotifier extends AuthStateNotifier {
  @override
  UserModelBase? build() {
    super.build();
    return null;
  }

  @override
  Future<void> getMe() async {}
}

class FakeSocialLoginService implements SocialLoginService {
  FakeSocialLoginService({this.error});

  final Object? error;

  @override
  Future<String> getToken() async => error == null ? 'social-token' : throw error!;
}

class FakeAuthRepository implements IAuthRepository {
  Object? loginError;
  Object? getMeError;
  final logins = <(String, String)>[];

  @override
  Future<LoginResponse> login(String type, String token) async {
    logins.add((type, token));
    if (loginError != null) throw loginError!;
    return const LoginResponse(accessToken: 'access', refreshToken: 'refresh');
  }

  @override
  Future<UserModel> getMe() async {
    if (getMeError != null) throw getMeError!;
    return UserModel(id: 1, name: '테스트', email: 'test@example.com', loginType: SocialLoginType.values.byName(logins.last.$1));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storage = FlutterSecureStorage();
  late FakeAuthRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeAuthRepository();
  });

  ProviderContainer makeContainer(SocialLoginType type, {Object? sdkError}) {
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(LoggedOutAuthStateNotifier.new),
        authRepositoryProvider.overrideWithValue(repository),
        socialLoginServiceProvider(type).overrideWithValue(FakeSocialLoginService(error: sdkError)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// 로그인하면서 거쳐 간 상태를 모은다.
  Future<(bool, List<UserModelBase?>)> login(ProviderContainer container, SocialLoginType type) async {
    final states = <UserModelBase?>[];
    container.listen(authStateProvider, (_, next) => states.add(next));
    final success = await container.read(authStateProvider.notifier).socialLogin(type);
    return (success, states);
  }

  for (final type in SocialLoginType.values) {
    group('${type.name} 로그인', () {
      test('성공하면 서버 토큰을 저장하고 UserModel 이 된다', () async {
        final (success, states) = await login(makeContainer(type), type);

        expect(success, isTrue);
        expect(states, [isA<UserModelLoading>(), isA<UserModel>()]);
        expect((states.last as UserModel).loginType, type);
        expect(repository.logins, [(type.name, 'social-token')]);
        expect(await storage.readAll(), {ACCESS_TOKEN_KEY: 'access', REFRESH_TOKEN_KEY: 'refresh'});
      });

      test('사용자가 취소하면 에러 없이 로그아웃 상태로 돌아간다', () async {
        final (success, states) = await login(makeContainer(type, sdkError: const CancelledException()), type);

        expect(success, isFalse);
        expect(states, [isA<UserModelLoading>(), isNull]); // UserModelError 를 거치면 실패 스낵바가 뜬다
        expect(repository.logins, isEmpty);
      });

      test('SDK 오류면 서버를 부르지 않고 UserModelError 가 된다', () async {
        final (success, states) = await login(makeContainer(type, sdkError: Exception('SDK 오류')), type);

        expect(success, isFalse);
        expect(states, [isA<UserModelLoading>(), isA<UserModelError>()]);
        expect(repository.logins, isEmpty);
      });
    });
  }

  test('서버 로그인이 실패하면 토큰을 저장하지 않고 UserModelError 가 된다', () async {
    repository.loginError = const ServerException(statusCode: 500);

    final (success, states) = await login(makeContainer(SocialLoginType.google), SocialLoginType.google);

    expect(success, isFalse);
    expect(states.last, isA<UserModelError>());
    expect(await storage.readAll(), isEmpty);
  });

  test('토큰 저장 후 내정보 요청이 실패하면 저장한 토큰을 지운다', () async {
    repository.getMeError = const NetworkException();

    final (success, states) = await login(makeContainer(SocialLoginType.google), SocialLoginType.google);

    expect(success, isFalse);
    expect(states.last, isA<UserModelError>());
    expect(await storage.readAll(), isEmpty);
  });

  test('서버 응답에 토큰이 없으면 LoginResponse 파싱이 실패한다', () {
    expect(() => LoginResponse.fromJson({'accessToken': 'access'}), throwsA(isA<TypeError>()));
  });

  group('Fake 로그인 설정', () {
    ProviderContainer container({required bool fake}) {
      final container = ProviderContainer(overrides: [useFakeLoginProvider.overrideWithValue(fake)]);
      addTearDown(container.dispose);
      return container;
    }

    test('켜져 있으면 키와 서버 없이 네 가지 모두 로그인된다', () async {
      final ref = container(fake: true);

      for (final type in SocialLoginType.values) {
        final token = await ref.read(socialLoginServiceProvider(type)).getToken();
        final repository = ref.read(authRepositoryProvider);
        await repository.login(type.name, token);
        expect((await repository.getMe()).loginType, type);
      }
    });

    test('꺼져 있으면 실제 SDK 와 서버를 연결한다', () {
      final ref = container(fake: false);

      expect(ref.read(socialLoginServiceProvider(SocialLoginType.google)), isA<GoogleLoginService>());
      expect(ref.read(socialLoginServiceProvider(SocialLoginType.apple)), isA<AppleLoginService>());
      expect(ref.read(socialLoginServiceProvider(SocialLoginType.kakao)), isA<KakaoLoginService>());
      expect(ref.read(socialLoginServiceProvider(SocialLoginType.naver)), isA<NaverLoginService>());
      expect(ref.read(authRepositoryProvider), isA<AuthRepository>());
    });
  });

  group('로그인 화면', () {
    Future<void> pumpScreen(WidgetTester tester, SocialLoginType type, {Object? sdkError}) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: makeContainer(type, sdkError: sdkError),
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ko'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SocialLoginScreen(),
          ),
        ),
      );
    }

    for (final type in SocialLoginType.values) {
      testWidgets('${type.name} 버튼을 누르면 ${type.name} 로그인을 한다', (tester) async {
        await pumpScreen(tester, type);
        await tester.tap(find.byKey(Key('${type.name}_login_button')));
        await tester.pumpAndSettle();

        expect(repository.logins, [(type.name, 'social-token')]);
      });
    }

    testWidgets('실패하면 스낵바를 띄우고, 취소하면 띄우지 않는다', (tester) async {
      await pumpScreen(tester, SocialLoginType.kakao, sdkError: const CancelledException());
      await tester.tap(find.byKey(const Key('kakao_login_button')));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, SocialLoginType.kakao, sdkError: Exception('SDK 오류'));
      await tester.tap(find.byKey(const Key('kakao_login_button')));
      await tester.pumpAndSettle();
      expect(find.text('로그인에 실패했습니다.'), findsOneWidget);
    });
  });
}
