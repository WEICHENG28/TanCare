import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;

/// The app version; a test keeps it equal to pubspec.yaml.
const appVersion = '0.1.0';

/// Where testers report problems and suggestions (GitHub issue form).
final feedbackUri = Uri.https('github.com', '/WEICHENG28/TanCare/issues/new', {
  'template': 'test_feedback.yml',
});

/// Notices for native code and fonts the Dart package list does not cover
/// (ADR 0004, ADR 0007). Shown on the licence page.
const bundledNotices = <(String, String)>[
  ('SQLCipher', 'assets/licenses/SQLCipher-LICENSE.txt'),
  ('OpenSSL', 'assets/licenses/OpenSSL-LICENSE.txt'),
  ('Noto Sans TC', 'assets/fonts/NotoSansTC-OFL.txt'),
];

var _registered = false;

/// Adds [bundledNotices] to the licence page, once.
void registerBundledLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    for (final (name, asset) in bundledNotices) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(asset));
    }
  });
}
