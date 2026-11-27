// ignore_for_file: constant_identifier_names
import 'dart:io';

import 'package:flutter_start_pack/common/const/env.dart';

/// Secure Storage Key
const ACCESS_TOKEN_KEY = 'ACCESS_TOKEN';
const REFRESH_TOKEN_KEY = 'REFRESH_TOKEN';
const THEME_MODE_KEY = 'THEME_MODE';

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

/// Splash 화면 노출 시간
const splashDuration = Duration(seconds: 3);
