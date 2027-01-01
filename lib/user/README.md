# User 도메인 설명

소셜 로그인(구글 / 애플 / 카카오 / 네이버)과 로그인 상태를 담당합니다.

## 상태 관리 구조

`authStateProvider` (`NotifierProvider`) 가 로그인 상태를 전역으로 관리합니다.

    null              → 로그아웃 상태
    UserModelLoading  → 앱 진입 중(Splash) 또는 로그인 처리 중
    UserModelError    → 로그인 실패
    UserModel         → 로그인 완료

## 로그인 흐름

네 가지 소셜 모두 `authStateProvider` 의 `socialLogin(type)` 하나로 처리합니다.
플랫폼마다 다른 부분(SDK 호출, 취소 신호)만 `SocialLoginService` 구현체가 맡습니다.

```
socialLoginServiceProvider(type).getToken()   → 플랫폼 토큰
  → authRepositoryProvider.login()            → 서버 accessToken / refreshToken
  → SecureStorage 에 저장
  → authRepositoryProvider.getMe()
  → state = UserModel (→ Lobby 자동 이동)
```

| 상황 | 결과 |
|------|------|
| 사용자가 취소 | `CancelledException` → `null` (스낵바 없음) |
| SDK / 서버 로그인 실패 | `UserModelError` → 실패 스낵바 |
| 토큰 저장 후 내정보 요청 실패 | 저장한 토큰을 지우고 `UserModelError` |

카카오는 카카오톡 로그인이 실패하면(카카오톡에 로그인되어 있지 않은 경우 등) 카카오계정으로 다시 시도합니다.

## Fake 로그인

`Env.useFakeLogin` 이 켜져 있으면 `fake_login.dart` 의 가짜 SDK / 서버를 사용합니다. (prod 에서는 항상 꺼짐)
실제 로그인에 필요한 키와 네이티브 설정은 루트 `README.md` 의 "소셜 로그인" 을 참고합니다.

## 폴더 구조

```
user/
├── login_service/      # SocialLoginService 와 구글 / 애플 / 카카오 / 네이버 구현체, Fake 로그인
├── model/              # UserModel (sealed UserModelBase), LoginResponse
├── provider/           # authStateProvider, socialLoginServiceProvider, authRepositoryProvider
├── repository/         # AuthRepository (서버 로그인 / 내정보)
├── view/               # SocialLoginScreen
└── view_component/     # SocialLoginButton
```
