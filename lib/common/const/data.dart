// ignore_for_file: constant_identifier_names
import 'dart:io';

import 'package:flutter_start_pack/common/const/env.dart';

/// Secure Storage Key
const ACCESS_TOKEN_KEY = 'ACCESS_TOKEN';
const REFRESH_TOKEN_KEY = 'REFRESH_TOKEN';
const THEME_MODE_KEY = 'THEME_MODE';
const SKIPPED_UPDATE_VERSION_KEY = 'SKIPPED_UPDATE_VERSION'; // 권장 업데이트에서 "나중에"를 누른 버전

/// 로컬 서버 ip 주소 (localhost 테스트 용)
const emulatorIp = '10.0.2.2:3000';  // Android Emulator
const simulatorIp = '127.0.0.1:3000'; // iOS Simulator

/// 현재 내 ip 주소 (로컬 서버 돌릴 때 사용)
final ip = Platform.isIOS ? simulatorIp : emulatorIp;

/// 서버 주소 (Flavor 별 주소는 env.dart 에서 관리)
///   flutter run --flavor staging
///   flutter run --dart-define=SERVER_URL=http://10.0.2.2:3000   (로컬 서버로 덮어쓰기)
final serverIP = Env.serverUrl;

/// 샘플 API 주소 (Retrofit 동작 확인용 Fake REST API)
const sampleServerIP = 'https://jsonplaceholder.typicode.com';

/// App Store 앱 ID (https://apps.apple.com/app/id{appStoreId} 의 숫자)
/// 업데이트 안내 시 서버가 storeUrl 을 주지 않으면 이 값으로 스토어 주소를 만든다.
/// TODO: 앱스토어 등록 후 실제 ID 로 변경
const appStoreId = '0000000000';

/// 소셜 로그인 키 (네이티브에도 같은 값이 필요한 항목은 README 의 "소셜 로그인" 참고)
/// TODO: 각 개발자 콘솔에서 발급받은 값으로 변경
const googleServerClientId = '000000000000-example.apps.googleusercontent.com'; // 웹 애플리케이션 유형의 클라이언트 ID
const kakaoNativeAppKey = '00000000000000000000000000000000';
const appleServiceId = 'com.example.flutterStartPack.service'; // Android 의 애플 로그인용 Services ID
const appleRedirectPath = '/auth/apple/callback'; // Android 의 애플 로그인 결과를 앱으로 돌려보내는 서버 경로

/// Splash 화면 노출 시간
const splashDuration = Duration(seconds: 3);
