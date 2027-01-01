import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// 앱에서 사용하는 권한 목록
///
/// 새 권한을 추가할 때는 네이티브 설정도 함께 추가해야 한다. (빠지면 항상 거부 상태로 나옴)
///   Android : android/app/src/main/AndroidManifest.xml 의 `<uses-permission>`
///   iOS     : ios/Runner/Info.plist 의 사용 이유 문구 (NS...UsageDescription)
///             ios/Podfile 의 post_install 에서 PERMISSION_XXX=1
enum AppPermission {
  camera(Permission.camera, Icons.photo_camera_outlined),
  photos(Permission.photos, Icons.photo_library_outlined),
  microphone(Permission.microphone, Icons.mic_none_rounded),
  location(Permission.locationWhenInUse, Icons.location_on_outlined),
  notification(Permission.notification, Icons.notifications_outlined);

  final Permission permission;
  final IconData icon;

  const AppPermission(this.permission, this.icon);

  /// 화면에 보여줄 권한 이름 (예 : 카메라)
  String get label => switch (this) {
    camera => '카메라',
    photos => '사진',
    microphone => '마이크',
    location => '위치',
    notification => '알림',
  };
}
