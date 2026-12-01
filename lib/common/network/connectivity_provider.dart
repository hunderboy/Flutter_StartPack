import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 네트워크 연결 상태 (true : 연결됨 / false : 끊김)
///
/// Wi-Fi / 모바일 데이터 같은 "연결 수단"이 있는지만 확인한다.
/// (Wi-Fi 에 붙어 있지만 실제 인터넷이 안 되는 경우는 감지하지 못하므로,
///  그런 경우는 API 요청 실패 시 NetworkException 으로 처리된다.)
///
/// 연결 상태 확인이 실패하면 자동 재시도 없이 isOnlineProvider 의 기본값을 사용한다.
///   final isOnline = ref.watch(isOnlineProvider);
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  yield _isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOnline).distinct();
}, retry: (_, _) => null);

/// 연결 상태를 아직 모르거나 확인에 실패하면 연결된 것으로 본다. (오프라인 배너 오탐 방지)
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).value ?? true;
});

bool _isOnline(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
