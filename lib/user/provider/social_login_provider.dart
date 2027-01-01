import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_start_pack/common/const/data.dart';
import 'package:flutter_start_pack/common/const/env.dart';
import 'package:flutter_start_pack/common/dio/dio.dart';
import 'package:flutter_start_pack/user/login_service/apple_login_service.dart';
import 'package:flutter_start_pack/user/login_service/fake_login.dart';
import 'package:flutter_start_pack/user/login_service/google_login_service.dart';
import 'package:flutter_start_pack/user/login_service/kakao_login_service.dart';
import 'package:flutter_start_pack/user/login_service/naver_login_service.dart';
import 'package:flutter_start_pack/user/login_service/social_login_service.dart';
import 'package:flutter_start_pack/user/model/user_model.dart';
import 'package:flutter_start_pack/user/repository/auth_repository.dart';

/// 가짜 로그인 사용 여부 (Env.useFakeLogin)
final useFakeLoginProvider = Provider<bool>((ref) => Env.useFakeLogin);

/// 로그인 방식에 맞는 SDK 서비스
final socialLoginServiceProvider = Provider.family<SocialLoginService, SocialLoginType>((ref, type) {
  if (ref.watch(useFakeLoginProvider)) return FakeSocialLoginService();

  return switch (type) {
    SocialLoginType.google => GoogleLoginService(),
    SocialLoginType.apple => AppleLoginService(),
    SocialLoginType.kakao => KakaoLoginService(),
    SocialLoginType.naver => NaverLoginService(),
  };
});

/// 서버 로그인 / 내정보 요청
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  if (ref.watch(useFakeLoginProvider)) return FakeAuthRepository();

  return AuthRepository(ref.watch(dioProvider), baseUrl: serverIP);
});
