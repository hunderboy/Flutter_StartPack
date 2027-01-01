# Flutter Start Pack

새 Flutter 프로젝트를 시작할 때 매번 만드는 기본 구조(상태관리[riverpod], 라우팅, 네트워크, 로그인 흐름, 테마, 알림)를 미리 갖춰둔 스타트 팩입니다.

<a href="https://www.mangomarket.ai.kr/service/flutterpack?ref=flutterpack&src=badge" target="_blank" rel="noopener"><img src="https://www.mangomarket.ai.krhttps://storage.googleapis.com/mango-verified-img/assets/img/bm/badge-light.svg" alt="Flutter StartPack - 검은망고 등록 서비스" width="220" height="48" /></a>

## 포함된 기능

| 영역 | 사용 기술 | 내용 |
|------|-----------|------|
| 상태관리 | flutter_riverpod 3.x | 전역 Provider 구조, 로그인 상태(`authStateProvider`) |
| 라우팅 | go_router | 로그인 상태에 따라 Splash / Login / Lobby 자동 전환 (RouterGuard) |
| 네트워크 | dio + retrofit + json_serializable | 토큰 자동 주입, 401 시 토큰 재발급 후 재전송 (동시 요청 대응) |
| 저장소 | flutter_secure_storage | 토큰 / 테마 설정 저장 |
| 로그인 | google_sign_in, sign_in_with_apple, kakao_flutter_sdk_user, flutter_naver_login | 구글 / 애플 / 카카오 / 네이버 로그인 (키와 서버를 연결하기 전에는 Fake 로그인으로 동작) |
| 테마 | Material 3 + ThemeExtension | 라이트 / 다크 / 시스템 전환, `context.colors.xxx` |
| 알림 | flutter_local_notifications | 즉시 / 예약 알림, 알림 탭 시 payload 경로로 이동 |
| 환경 분리 | Flavor (dev / staging / prod) | 환경별 앱 이름, 번들 ID, 서버 주소 분리 (한 기기에 동시 설치 가능) |
| 에러 처리 | AppException + connectivity_plus | 에러 종류별 공통 문구, 네트워크 끊김 배너 |
| 페이지네이션 | PaginationNotifier + PaginationListView | 커서 기반 무한스크롤, 새로고침, 다음 페이지 실패 시 다시 시도 |
| 아이콘 / 스플래시 | flutter_launcher_icons + flutter_native_splash | 앱 아이콘, Flutter 엔진이 뜨기 전 네이티브 스플래시 |
| 업데이트 체크 | package_info_plus + url_launcher | 앱 시작 시 최소 / 최신 버전과 비교해 강제 / 권장 업데이트 안내 |
| 권한 처리 | permission_handler | 권한 요청 → 설명 다이얼로그 → OS 팝업 → 설정 이동 안내를 한 함수로 |

## 시작하기

> 새 프로젝트로 쓰려면 아래 ["새 프로젝트 시작하기"](#새-프로젝트-시작하기)를 먼저 보세요.

Flutter 3.44 이상과 Dart 3.12 이상이 필요합니다. Android 빌드 설정은 Flutter 3.50.1 기준이며 Gradle 9.5.0, AGP 9.3.1, JDK 17 이상을 사용합니다.

```bash
flutter pub get
```

```bash
flutter run
```

`--flavor` 없이 실행하면 `dev` 로 실행됩니다. (`pubspec.yaml` 의 `default-flavor`)

### 환경 분리 (Flavor)

| Flavor | 앱 이름 | Android applicationId | iOS Bundle ID | 서버 |
|--------|---------|----------------------|---------------|------|
| dev | Start Pack Dev | `com.example.flutter_start_pack.dev` | `com.example.flutterStartPack.dev` | `https://dev-api.example.com` |
| staging | Start Pack Stg | `com.example.flutter_start_pack.staging` | `com.example.flutterStartPack.staging` | `https://staging-api.example.com` |
| prod | Flutter Start Pack | `com.example.flutter_start_pack` | `com.example.flutterStartPack` | `https://api.example.com` |

```bash
flutter run --flavor staging
```

```bash
flutter build appbundle --flavor prod
```

```bash
flutter build ipa --flavor prod
```

- 서버 주소는 `lib/common/const/env.dart` 에서 Flavor 별로 관리합니다. 코드에서는 `Env.flavor`, `Env.serverUrl`, `Env.isProd` 로 사용합니다.
- 로컬 서버처럼 잠깐 다른 주소를 쓰려면 `--dart-define=SERVER_URL=http://10.0.2.2:3000` 으로 덮어씁니다.
- dev / staging 은 화면 우측 상단에 `DEV` / `STAGING` 리본이 표시됩니다. (prod 는 숨김)
- 네이티브 설정
  - Android : `android/app/build.gradle.kts` 의 `productFlavors` (앱 이름은 `resValue("string", "app_name", ...)`)
  - iOS : Xcode scheme `dev` / `staging` / `prod`, Build Configuration `Debug-dev` 등 9개, `ios/Flutter/{Configuration}.xcconfig`
    - 앱 이름 / 번들 ID : Runner 타겟 Build Settings 의 `APP_DISPLAY_NAME`, `PRODUCT_BUNDLE_IDENTIFIER`
    - Podfile 의 `project 'Runner', {...}` 에 Configuration 이 모두 등록되어 있어야 합니다.
- Xcode 에서 직접 실행할 때도 `Runner` 대신 `dev` / `staging` / `prod` scheme 을 선택합니다.

### 해외 배포 시 다국어 적용

이 템플릿은 한국어 전용이라 문구를 화면에 직접 씁니다. 해외 배포가 필요해지면 아래 순서로 적용합니다.

1. `pubspec.yaml` 에 `intl: any` 와 `flutter:` 아래 `generate: true` 를 추가합니다. (`flutter_localizations` 는 이미 있습니다)
2. 루트에 `l10n.yaml` 을 만들고 `arb-dir`, `template-arb-file`, `output-localization-file` 을 설정합니다.
3. 화면의 한국어 문구를 `app_ko.arb`, `app_en.arb` 로 옮기고 `flutter gen-l10n` 을 실행합니다. `AppException.message`, `AppPermission.label` 의 문구도 함께 옮깁니다.
4. `main.dart` 의 `localizationsDelegates`, `supportedLocales` 를 `AppLocalizations` 의 값으로 바꿉니다.
5. iOS `Info.plist` 의 `CFBundleLocalizations` 에 언어 코드를 추가합니다.

자세한 내용은 [Flutter 공식 문서](https://docs.flutter.dev/ui/internationalization)를 참고하세요.

### 앱 아이콘 / 네이티브 스플래시

원본 이미지는 `asset/app/` 에 있고, 설정은 `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` 에 있습니다.
이미지나 색을 바꾼 뒤 아래 명령으로 Android / iOS 파일을 다시 생성합니다.

```bash
dart run flutter_launcher_icons
```

```bash
dart run flutter_native_splash:create
```

| 파일 | 크기 | 용도 |
|------|------|------|
| `app_icon.png` | 1024x1024, 투명 없음 | iOS 아이콘 / Android 기본 아이콘 |
| `app_icon_foreground.png` | 1024x1024, 투명 배경 | Android Adaptive Icon 전경 (가운데 66% 안에 로고) |
| `splash_logo.png` | 320x320, 투명 배경 | 네이티브 스플래시 로고 (80dp) |
| `splash_logo_android12.png` | 1152x1152, 투명 배경 | Android 12+ 스플래시 (가운데 768px 원 안에 로고) |

- 네이티브 스플래시는 Flutter `SplashScreen` 과 같은 배경색(`#146EFF`)과 같은 크기의 로고를 써서 자연스럽게 이어집니다.
- `flutter_launcher_icons` 0.14.4 는 iOS 아이콘을 생성할 때 `project.pbxproj` 의 `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` 를 `AppIcon` 으로 잘못 바꿉니다. 실행 후 `YES` 로 되돌려 주세요.

### 강제 / 권장 업데이트

앱을 켤 때 Splash 에서 서버의 버전 정보와 설치된 앱 버전(`pubspec.yaml` 의 `version`)을 비교합니다.

```
GET /app/version?platform=ios   →   { "minVersion": "1.2.0", "latestVersion": "1.4.0", "storeUrl": "..." }

현재 < minVersion     → 강제 업데이트 화면 (/update, 다른 화면으로 못 감)
현재 < latestVersion  → Splash 에서 권장 업데이트 다이얼로그 ("나중에" 를 누른 버전은 다시 안 물어봄)
그 외 / 확인 실패     → 평소대로 진행 (서버 오류나 5초 시간 초과로 사용자를 막지 않음)
```

- 코드는 `lib/common/app_update/` 에 있습니다. 화면 전환은 RouterGuard 가 `appUpdateProvider` 상태를 보고 정합니다.
- 서버 경로와 응답 형식은 `app_version_repository.dart` 에서 맞춥니다. Firebase Remote Config 를 쓰려면 `IAppVersionRepository` 를 구현해서 `appVersionRepositoryProvider` 만 바꿉니다. (파일 안에 예시 있음)
- 서버가 `storeUrl` 을 주지 않으면 Android 는 패키지 이름으로 플레이스토어 주소를, iOS 는 `lib/common/const/data.dart` 의 `appStoreId` 로 앱스토어 주소를 만듭니다.
- 지금은 서버(`example.com`)가 없어서 확인이 실패하고 그대로 진행됩니다. 실제 서버를 연결하기 전까지는 이 상태가 정상입니다.

### 권한 처리

권한이 필요한 기능을 쓰기 직전에 `requestAppPermission` 을 호출합니다.

```dart
final granted = await requestAppPermission(
  context,
  ref,
  AppPermission.camera,
  rationale: '프로필 사진을 찍으려면 카메라 권한이 필요해요.', // (선택) OS 팝업 전 설명
);
if (!granted) return;
```

```
허용됨 (granted / limited / provisional) → true
아직 안 물어봄 (denied)                  → (rationale 이 있으면) 설명 다이얼로그 → OS 권한 팝업
설정에서 꺼짐 (permanentlyDenied)         → "설정으로 이동" 다이얼로그 → 앱 설정 화면, false
기기에서 제한 (restricted)               → false
```

- OS 팝업 요청 결과가 permanentlyDenied 여도 설정 다이얼로그를 띄웁니다. (Android 는 "다시 묻지 않음" 상태여도 팝업 없이 거부만 돌아오는 경우가 있음)
- 코드는 `lib/common/permission/` 에 있고, 테스트 화면은 마이 탭 → 권한 테스트입니다.
- `permission_handler` 는 12.x 로 고정했습니다. 13.x(permission_handler_android 14.x)는 compileSdk 37이 필요하며 현재 프로젝트는 Flutter 기본 compileSdk 36을 사용합니다.
- 지금은 카메라 / 사진 / 마이크 / 위치 / 알림 5개가 설정되어 있습니다. **쓰지 않는 권한은 세 곳에서 모두 지우세요.** 앱스토어 / 플레이스토어 심사에서 쓰지 않는 권한을 문제 삼을 수 있습니다.
  - `lib/common/permission/app_permission.dart` 의 `AppPermission`
  - Android : `android/app/src/main/AndroidManifest.xml` 의 `<uses-permission>`
  - iOS : `ios/Runner/Info.plist` 의 `NS...UsageDescription` 문구, `ios/Podfile` 의 `PERMISSION_XXX=1`
- 새 권한을 추가할 때도 위 세 곳을 함께 추가합니다. iOS 는 Podfile 을 고친 뒤 `pod install` 을 다시 실행해야 하고, 사용 이유 문구가 없으면 권한을 요청할 때 앱이 종료됩니다.
- iOS 플러그인은 CocoaPods 로 연결합니다. (`pubspec.yaml` 의 `enable-swift-package-manager: false`) Swift Package Manager 로 바꾸면 Podfile 의 `PERMISSION_XXX` 가 무시되고, Xcode 에서 직접 실행할 때 모든 권한이 거부됩니다.
- iOS 사용 이유 문구(`Info.plist`)는 예시 문구라서 앱에 맞게 바꿔야 합니다.

### 소셜 로그인

```
SocialLoginService.getToken()   플랫폼 SDK 로그인 → 플랫폼 토큰
  → POST /auth/login/{type}     { "token": "..." } → { "accessToken": "...", "refreshToken": "..." }
  → SecureStorage 저장 → GET /users/me → UserModel → Lobby 로 자동 이동
```

- 코드는 `lib/user/` 에 있습니다. (`lib/user/README.md` 참고)
- **Fake 로그인** : 기본값은 가짜 로그인이라 키와 서버 없이 네 버튼 모두 1초 뒤 더미 유저로 로그인됩니다. prod 에서는 항상 실제 로그인을 사용합니다.
- 실제 로그인을 확인하려면 아래 키를 넣고 이렇게 실행합니다.

```bash
flutter run --dart-define=FAKE_LOGIN=false
```

| 소셜 | 서버에 보내는 토큰 | Dart (`lib/common/const/data.dart`) | Android | iOS (`ios/Runner/Info.plist`) |
|------|------|------|------|------|
| 구글 | idToken | `googleServerClientId` (웹 유형 클라이언트 ID) | 콘솔에 패키지 이름과 SHA-1 등록 | `GIDClientID`, URL Scheme(거꾸로 쓴 클라이언트 ID) |
| 애플 | identityToken | `appleServiceId`, `appleRedirectPath` (Android 용) | 서버가 결과를 `signinwithapple://callback` 으로 돌려줘야 함 | App ID 에 Sign in with Apple 켜기 (`Runner.entitlements`) |
| 카카오 | accessToken | `kakaoNativeAppKey` | `build.gradle.kts` 의 `kakaoNativeAppKey`, 콘솔에 키 해시 등록 | URL Scheme `kakao{네이티브 앱 키}` |
| 네이버 | accessToken | (없음) | `build.gradle.kts` 의 `naver_client_id`, `naver_client_secret` | `NidClientID`, `NidClientSecret`, `NidUrlScheme`, URL Scheme |

- Flavor 마다 앱 ID 가 다르므로 각 콘솔에 `.dev`, `.staging` 앱 ID 도 등록합니다.
- `flutter_naver_login` 2.2.0 이 Built-in Kotlin 을 아직 지원하지 않아 `android/gradle.properties` 의 `android.builtInKotlin` 을 `false` 로 둡니다. 지원 버전이 나오거나 네이버 로그인을 지우면 `true` 로 되돌리고 `settings.gradle.kts` 의 Kotlin 플러그인 줄을 삭제합니다.
- 구글과 네이버 SDK 때문에 iOS 최소 버전은 15.0 입니다.
- 네이버 Client Secret 은 SDK 가 앱 안에 넣도록 요구합니다. 앱에서 꺼내 볼 수 있는 값이므로 서버 전용 비밀 키와 같은 값을 쓰지 마세요.
- `Runner.entitlements` 의 Sign in with Apple 은 유료 Apple Developer 계정이 필요합니다. 무료 계정으로 실기기에 설치하려면 Xcode 의 Signing & Capabilities 에서 잠시 지웁니다.
- 쓰지 않는 소셜은 `SocialLoginType`, 해당 `LoginService`, 로그인 버튼, 패키지, 위 네이티브 설정을 함께 지웁니다.

### 코드 생성

모델(`@JsonSerializable`)이나 Repository(`@RestApi`)를 수정한 뒤에는 코드를 다시 생성합니다.

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 테스트

```bash
flutter test
```

| 테스트 | 확인 내용 |
|--------|-----------|
| `test/common/dio/custom_interceptor_test.dart` | 토큰 주입, 동시 401 시 재발급 1회, Refresh 만료 시 로그아웃 |
| `test/common/route/router_guard_test.dart` | 유저 상태에 따른 Splash / Login / Lobby 화면 전환, 강제 업데이트 화면 / 권장 업데이트 다이얼로그 |
| `test/common/error/app_exception_test.dart` | DioException → AppException 변환, 화면 문구 선택 |
| `test/common/pagination/pagination_test.dart` | 커서로 다음 페이지 이어 붙이기, 중복 요청 방지, 실패 / 새로고침, 무한스크롤 위젯 |
| `test/common/app_update/` | 버전 비교, 강제 / 권장 / 없음 판단, "나중에" 저장, 확인 실패 시 진행 |
| `test/common/permission/permission_request_test.dart` | 권한 상태별 흐름 (설명 다이얼로그, OS 요청, 설정 이동, 취소) |
| `test/user/` | 소셜 로그인 성공 / 취소 / 실패, 토큰 저장과 삭제, SDK 별 취소 신호, 로그인 API 경로, 로그인 버튼 |

## 폴더 구조

기능(도메인) 단위로 폴더를 나누고, 각 폴더의 README 에 자세한 설명이 있습니다.

```
lib/
├── main.dart     # 앱 진입점 (세로 고정, 알림 초기화, ProviderScope)
├── common/       # 공통 : 상수, dio, 라우팅, 테마, 알림, 공통 UI   → lib/common/README.md
├── user/         # 소셜 로그인, 로그인 상태(authStateProvider)          → lib/user/README.md
└── lobby/        # 로그인 후 메인 화면 (탭 : 홈 / 검색 / 마이)       → lib/lobby/README.md
```

각 도메인 폴더 안은 아래 규칙을 따릅니다.

```
model/            # 데이터 모델
provider/         # Riverpod Provider
repository/       # Retrofit Repository (필요할 때 추가, common/dio/sample 참고)
view/             # 화면
view_component/   # 해당 도메인 전용 UI 컴포넌트
```

## 화면 전환 흐름

화면에서 직접 `context.go()` 하지 않고 `authStateProvider` 상태만 바꾸면 `RouterGuardProvider` 가 화면을 결정합니다.

```
앱 실행 → UserModelLoading → /splash
           ├─ null / UserModelError → /login
           └─ UserModel             → /  (Lobby)
로그아웃 → null → /login
```

## 새 프로젝트 시작하기

이 저장소는 GitHub 템플릿 저장소입니다. 아래 순서대로 내 프로젝트를 만듭니다.

### 1. 템플릿으로 저장소 만들기

1. 이 저장소 상단의 **Use this template → Create a new repository** 를 누릅니다.
2. Owner, 저장소 이름, Public / Private 을 정하고 생성합니다.
3. 만든 저장소를 clone 하고, 바꾸기 전에 한 번 실행해 정상 동작을 확인합니다.

```bash
flutter pub get
flutter run
```

> 새 저장소에는 파일만 복사되고 커밋 이력은 없으며, 이 저장소와 연결되지 않습니다.
> 저장소 이름은 바뀌지만 **코드 안의 패키지 이름과 앱 ID 는 그대로**이므로 아래 단계를 꼭 진행합니다.

### 2. 프로젝트 이름 / 앱 ID 변경 (가장 먼저)

모든 파일에 퍼져 있으므로 다른 작업보다 먼저 한 번에 바꿉니다.

- [ ] `pubspec.yaml` 의 `name`, `description` 변경
- [ ] `lib/`, `test/` 의 import 경로 `package:flutter_start_pack/` 일괄 변경
- [ ] Android : `android/app/build.gradle.kts` 의 `namespace`, `applicationId`, Flavor 별 `app_name`
- [ ] Android : `MainActivity.kt` 의 `package` 선언과 폴더 경로(`kotlin/com/example/flutter_start_pack/`) 변경
- [ ] iOS : Xcode Runner 타겟 Build Settings 의 `PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME` (Configuration 9개 모두)
- [ ] iOS : `ios/Runner/Info.plist` 의 `CFBundleName`

변경 후 남은 곳이 없는지 확인하고 다시 빌드합니다.

```bash
grep -rn "flutter_start_pack\|flutterStartPack\|Start Pack" .
flutter clean && flutter pub get && (cd ios && pod install)
flutter run --flavor dev
```

### 3. AI 지침 문서 수정

`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `AI-Rules.md` 에는 "범용 템플릿으로 만든다"는 지침이 있습니다.
그대로 두면 AI 도구가 앱 기능도 템플릿처럼 만들기 때문에, 프로젝트 이름과 앱 설명으로 바꿉니다. 이 README 도 새 앱에 맞게 고칩니다.

### 4. 브랜딩

- [ ] `asset/app/` 의 아이콘 / 스플래시 이미지 교체 (크기는 "앱 아이콘 / 네이티브 스플래시" 참고)
- [ ] 스플래시 배경색 `#146EFF` 를 `flutter_native_splash.yaml` 과 `SplashScreen` 에서 같은 값으로 변경
- [ ] `lib/common/theme/` 의 브랜드 컬러 변경
- [ ] 생성 명령 실행 후, `project.pbxproj` 의 `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` 를 `YES` 로 되돌리기

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

### 5. 권한 정리

- [ ] 쓰지 않는 권한을 `AppPermission`, `AndroidManifest.xml`, `Info.plist`, `Podfile` 네 곳에서 모두 삭제 ("권한 처리" 참고)
- [ ] 남긴 권한의 iOS 사용 이유 문구를 앱에 맞게 수정 후 `pod install`

### 6. 서버 연동 (서버 스펙이 정해진 뒤)

- [ ] `lib/common/const/env.dart` : Flavor 별 서버 주소
- [ ] `lib/common/dio/dio.dart` : 토큰 재발급 경로(`refreshPath`)와 응답 파싱
- [ ] `lib/common/error/app_exception.dart` : 서버 에러 메세지 파싱(`_parseServerMessage`)
- [ ] `lib/user/repository/auth_repository.dart`, `login_response.dart`, `user_model.dart` : 로그인 / 내정보 API 경로와 응답 형식
- [ ] 소셜 로그인 키 입력 ("소셜 로그인" 참고) 후 `Env.useFakeLogin` 과 `fake_login.dart` 삭제
- [ ] `lib/user/provider/auth_state_provider.dart` : 자동 로그인(`getMe`)
- [ ] `lib/common/pagination/` : 응답 형식(`CursorPagination`), 파라미터 이름(`PaginationParams`)
- [ ] `lib/common/app_update/repository/app_version_repository.dart` : 버전 API 경로와 응답 형식

모델 / Repository 를 수정한 뒤에는 `dart run build_runner build --delete-conflicting-outputs` 를 실행합니다.

### 7. 샘플 정리와 마무리

- [ ] 샘플 삭제 : `common/dio/sample/`, 알림 / 권한 테스트 화면과 연결된 라우트, `data.dart` 의 `sampleServerIP`
  - `test/common/route/router_guard_test.dart` 가 샘플을 사용하므로 테스트도 함께 수정
- [ ] 로그인 화면 등 화면에 직접 쓴 문구를 앱에 맞게 변경
- [ ] `pubspec.yaml` 의 `version` 설정
- [ ] 앱스토어 등록 후 `lib/common/const/data.dart` 의 `appStoreId` 변경
- [ ] `flutter test` 통과 확인 후 첫 커밋
