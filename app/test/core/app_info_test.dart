import 'dart:io';

import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/core/app_info.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('appVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: (\S+)\+\d+$',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });

  test('bundled notices reach the licence page, once', () async {
    registerBundledLicenses();
    registerBundledLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    for (final (name, _) in bundledNotices) {
      final matching = entries.where((e) => e.packages.contains(name));
      expect(matching, hasLength(1), reason: name);
      expect(matching.single.paragraphs.map((p) => p.text).join(), isNotEmpty);
    }
    final openssl = entries.singleWhere((e) => e.packages.contains('OpenSSL'));
    expect(
      openssl.paragraphs.map((p) => p.text).join(' '),
      contains('Apache License'),
    );
  });

  test('feedback goes to the test feedback form', () {
    expect(feedbackUri.toString(), contains('template=test_feedback.yml'));
    expect(
      File('../.github/ISSUE_TEMPLATE/test_feedback.yml').existsSync(),
      isTrue,
    );
  });
}
