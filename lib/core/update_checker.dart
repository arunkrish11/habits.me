import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

enum UpdateState { upToDate, available, failed }

class UpdateResult {
  const UpdateResult(
    this.state, {
    this.latest = '',
    this.releaseUrl = UpdateChecker.releasesPage,
    this.downloadUrl,
  });
  final UpdateState state;
  final String latest; // for example 2.1.0
  final String releaseUrl; // the release page
  final String? downloadUrl; // direct APK link, if the release has one
}

class UpdateChecker {
  static const _api =
      'https://api.github.com/repos/arunkrish11/habits.me/releases/latest';
  static const releasesPage =
      'https://github.com/arunkrish11/habits.me/releases/latest';

  // Needs internet. Only runs when the user taps the button.
  static Future<UpdateResult> check() async {
    try {
      final res = await http
          .get(Uri.parse(_api),
              headers: {'Accept': 'application/vnd.github+json'})
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return const UpdateResult(UpdateState.failed);

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = json['tag_name'] as String;
      final latest = tag.startsWith('v') ? tag.substring(1) : tag;
      final current = (await PackageInfo.fromPlatform()).version;

      if (!_isNewer(latest, current)) {
        return UpdateResult(UpdateState.upToDate, latest: latest);
      }

      String? apk;
      for (final a in (json['assets'] as List? ?? [])) {
        final m = a as Map;
        final name = ((m['name'] as String?) ?? '').toLowerCase();
        if (name.endsWith('.apk')) {
          apk = m['browser_download_url'] as String?;
          break;
        }
      }
      return UpdateResult(
        UpdateState.available,
        latest: latest,
        releaseUrl: (json['html_url'] as String?) ?? releasesPage,
        downloadUrl: apk,
      );
    } catch (_) {
      return const UpdateResult(UpdateState.failed);
    }
  }

  static bool _isNewer(String latest, String current) {
    List<int> parse(String v) => v
        .split('+')
        .first
        .split('.')
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final a = parse(latest), b = parse(current);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}