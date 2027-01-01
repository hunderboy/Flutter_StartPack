import 'package:flutter/services.dart';

/// 실행 환경 (Flavor)
///
///   flutter run                      → dev (pubspec.yaml 의 default-flavor)
///   flutter run --flavor staging
///   flutter build apk --flavor prod
///   flutter build ipa --flavor prod
///
/// Flavor 별로 앱 이름 / 번들 ID 가 달라 한 기기에 dev, staging, prod 앱을 같이 설치할 수 있다.
///   Android : android/app/build.gradle.kts 의 productFlavors
///   iOS     : Xcode scheme (dev / staging / prod) + Build Configuration (Debug-dev 등)
enum Flavor {
  dev,
  staging,
  prod;

  /// --flavor 로 지정한 값 (Flutter 가 appFlavor 로 전달해준다)
  static final Flavor current = Flavor.values.firstWhere(
    (flavor) => flavor.name == appFlavor,
    orElse: () => Flavor.dev,
  );
}

/// Flavor 별 환경 설정
abstract final class Env {
  static Flavor get flavor => Flavor.current;

  static bool get isProd => flavor == Flavor.prod;

  /// 가짜 로그인 사용 여부 : 소셜 로그인 키와 서버 없이 로그인 후 화면을 개발할 때 쓴다.
  /// 실수로 배포되지 않도록 prod 에서는 항상 꺼진다.
  ///   실제 로그인 확인 : flutter run --dart-define=FAKE_LOGIN=false
  static bool get useFakeLogin => !isProd && const bool.fromEnvironment('FAKE_LOGIN', defaultValue: true);

  /// 서버 주소
  /// --dart-define=SERVER_URL=... 을 주면 Flavor 설정보다 우선한다. (로컬 서버 테스트 등)
  static String get serverUrl {
    const override = String.fromEnvironment('SERVER_URL');
    if (override.isNotEmpty) return override;

    // TODO: 실제 서버 주소로 변경
    return switch (flavor) {
      Flavor.dev => 'https://dev-api.example.com',
      Flavor.staging => 'https://staging-api.example.com',
      Flavor.prod => 'https://api.example.com',
    };
  }
}
