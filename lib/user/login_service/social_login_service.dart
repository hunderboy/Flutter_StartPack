/// 소셜 플랫폼 SDK 로그인 (구글 / 애플 / 카카오 / 네이버 공통 인터페이스)
///
/// SDK 마다 다른 호출 방법과 취소 신호를 이 안에서 하나로 맞춘다.
/// 이후 과정(서버 로그인, 토큰 저장)은 AuthStateNotifier 가 똑같이 처리한다.
abstract interface class SocialLoginService {
  /// 서버에 보낼 플랫폼 토큰을 반환한다.
  ///   사용자가 취소하면 : CancelledException
  ///   그 밖의 실패     : SDK 예외를 그대로 던진다 (null 로 바꾸면 원인을 알 수 없다)
  Future<String> getToken();
}
