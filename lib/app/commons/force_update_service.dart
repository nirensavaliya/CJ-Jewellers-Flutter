import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_version_config.dart';

class ForceUpdateService {
  ForceUpdateService._();

  // TODO(ZEVORA): Zevora ki apni version-config file ka URL yaha set karna hai.
  // Abhi khali hai, isliye force-update check kuch nahi karega.
  static const String configUrl = '';

  static Future<AppVersionConfig?> fetchConfig() async {
    try {
      final response = await http
          .get(Uri.parse(configUrl))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      return AppVersionConfig.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  static Future<String> currentAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  /// Returns true when installed version is lower than [minimum].
  static bool isVersionLower(String current, String minimum) {
    List<int> parse(String value) {
      final cleaned = value.split('+').first.trim();
      return cleaned
          .split('.')
          .map((part) => int.tryParse(part.trim()) ?? 0)
          .toList();
    }

    final currentParts = parse(current);
    final minimumParts = parse(minimum);
    final length = currentParts.length > minimumParts.length
        ? currentParts.length
        : minimumParts.length;

    for (var i = 0; i < length; i++) {
      final c = i < currentParts.length ? currentParts[i] : 0;
      final m = i < minimumParts.length ? minimumParts[i] : 0;
      if (c < m) return true;
      if (c > m) return false;
    }
    return false;
  }

  static Future<bool> shouldForceUpdate(AppVersionConfig config) async {
    if (!config.forceUpdate) return false;
    final current = await currentAppVersion();
    final minimum =
        Platform.isIOS ? config.iosMinVersion : config.androidMinVersion;
    return isVersionLower(current, minimum);
  }

  static Future<void> openStore(AppVersionConfig config) async {
    final raw = Platform.isIOS ? config.iosStoreUrl : config.androidStoreUrl;
    if (raw.trim().isEmpty) return;
    final uri = Uri.parse(raw.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
