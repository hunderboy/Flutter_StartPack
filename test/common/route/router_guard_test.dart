import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_start_pack/common/dio/sample/sample_post_model.dart';
import 'package:flutter_start_pack/common/dio/sample/sample_post_pagination.dart';
import 'package:flutter_start_pack/common/pagination/model/cursor_pagination_model.dart';
import 'package:flutter_start_pack/common/pagination/model/pagination_params.dart';
import 'package:flutter_start_pack/common/pagination/repository/base_pagination_repository.dart';
import 'package:flutter_start_pack/common/notification/notification_tap_handler.dart';
import 'package:flutter_start_pack/common/view/splash_screen.dart';
import 'package:flutter_start_pack/lobby/lobby_screen.dart';
import 'package:flutter_start_pack/main.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/provider/user_me_provider.dart';
import 'package:flutter_start_pack/user/view/social_login_screen.dart';

/// Splash 대기(getMe) 없이 상태를 직접 바꿀 수 있는 테스트용 Notifier
class FakeUserMeNotifier extends UserMeStateNotifier {
  FakeUserMeNotifier() : super(storage: const FlutterSecureStorage());

  @override
  Future<void> getMe() async {}

  void setUser(UserModelBase? user) => state = user;
}

/// Lobby 홈 탭이 실제 API 를 호출하지 않도록 빈 목록을 돌려주는 Repository
class _EmptyPostRepository implements IBasePaginationRepository<SamplePostModel> {
  @override
  Future<CursorPagination<SamplePostModel>> paginate({PaginationParams params = const PaginationParams()}) async =>
      CursorPagination(meta: CursorPaginationMeta(hasMore: false), data: []);
}

final _dummyUser = UserModel(
  id: 1,
  name: '테스트',
  email: 'test@example.com',
  loginType: SocialLoginType.google,
);

void main() {
  late FakeUserMeNotifier userMe;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    userMe = FakeUserMeNotifier();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userMeProvider.overrideWith((ref) => userMe),
          notificationTapHandlerProvider.overrideWith((ref) {}),
          samplePostPaginationRepositoryProvider.overrideWithValue(_EmptyPostRepository()),
        ],
        child: const App(),
      ),
    );
    await tester.pump();
  }

  /// Splash 의 CircularProgressIndicator 때문에 pumpAndSettle 대신 몇 프레임만 진행한다.
  Future<void> changeUser(WidgetTester tester, UserModelBase? user) async {
    userMe.setUser(user);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('앱 진입 시(Loading) Splash 화면을 보여준다', (tester) async {
    await pumpApp(tester);

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('로그인 정보가 없으면(null) 로그인 화면으로 이동한다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('로그인에 실패하면(Error) 로그인 화면에 머무른다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);
    await changeUser(tester, UserModelError(message: 'fail'));

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('로그인하면(UserModel) Lobby 로, 로그아웃하면 다시 로그인 화면으로 이동한다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);
    await changeUser(tester, _dummyUser);

    expect(find.byType(LobbyScreen), findsOneWidget);

    await changeUser(tester, null);

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });
}
