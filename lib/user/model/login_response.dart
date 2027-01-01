import 'package:json_annotation/json_annotation.dart';

part 'login_response.g.dart';

/// 서버 로그인 응답
/// 토큰이 빠져 있으면 파싱에서 실패하므로, 빈 토큰이 저장되지 않는다.
/// TODO: 서버 스펙에 맞게 필드 이름 수정
@JsonSerializable()
class LoginResponse {
  final String accessToken;
  final String refreshToken;

  const LoginResponse({required this.accessToken, required this.refreshToken});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}
