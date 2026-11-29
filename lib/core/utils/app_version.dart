import 'package:package_info_plus/package_info_plus.dart';

class AppVersion {
  AppVersion._();

  static Future<String> getVersion() async {
    final info = await PackageInfo.fromPlatform();

    return info.version;
  }

  static Future<String> getVersionWithBuild() async {
    final info = await PackageInfo.fromPlatform();

    return '${info.version} (Build ${info.buildNumber})';
  }
}