import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/locales.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/features/alerts/emergency_page.dart';
import 'package:tancare/features/avatar/avatar_page.dart';
import 'package:tancare/features/checkin/checkin_page.dart';
import 'package:tancare/features/clinics/clinic_list_page.dart';
import 'package:tancare/features/contributions/contribution_page.dart';
import 'package:tancare/features/pets/pet_detail_page.dart';
import 'package:tancare/features/pets/pet_form_page.dart';
import 'package:tancare/features/pets/pet_list_page.dart';
import 'package:tancare/features/settings/consent_page.dart';
import 'package:tancare/features/settings/settings_page.dart';
import 'package:tancare/features/summary/summary_page.dart';
import 'package:tancare/features/timeline/photo_page.dart';
import 'package:tancare/features/timeline/timeline_page.dart';
import 'package:tancare/features/triage/red_flag_page.dart';
import 'package:tancare/features/triage/triage_result_page.dart';
import 'package:tancare/features/visits/visit_form_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Builds the app's routes.
GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const PetListPage(),
      routes: [
        GoRoute(
          path: 'pets/new',
          builder: (context, state) => const PetFormPage(),
        ),
        GoRoute(
          path: 'pets/:id',
          builder: (context, state) =>
              PetDetailPage(petId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  PetFormPage(petId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'checkin',
              builder: (context, state) =>
                  CheckInPage(petId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'redflags',
              builder: (context, state) {
                final q = state.uri.queryParameters;
                return RedFlagPage(
                  petId: state.pathParameters['id']!,
                  entry: TriageEntry.values.firstWhere(
                    (e) => e.code == q['entry'],
                    orElse: () => TriageEntry.redFlag,
                  ),
                  alertId: q['alert'],
                  ownerReportedWorse: q['worse'] == '1',
                );
              },
            ),
            GoRoute(
              path: 'triage/:sessionId',
              builder: (context, state) => TriageResultPage(
                petId: state.pathParameters['id']!,
                sessionId: state.pathParameters['sessionId']!,
                notified: state.uri.queryParameters['notified'] == '1',
              ),
            ),
            GoRoute(
              path: 'timeline',
              builder: (context, state) =>
                  TimelinePage(petId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'summary',
              builder: (context, state) =>
                  SummaryPage(petId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'visits/new',
              builder: (context, state) =>
                  VisitFormPage(petId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'visits/:visitId',
              builder: (context, state) => VisitFormPage(
                petId: state.pathParameters['id']!,
                visitId: state.pathParameters['visitId'],
              ),
            ),
            GoRoute(
              path: 'photos/:photoId',
              builder: (context, state) =>
                  PhotoPage(photoId: state.pathParameters['photoId']!),
            ),
            GoRoute(
              path: 'avatar',
              builder: (context, state) =>
                  AvatarPage(petId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'alerts/:alertId',
              builder: (context, state) => EmergencyPage(
                petId: state.pathParameters['id']!,
                alertId: state.pathParameters['alertId']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'clinics',
          builder: (context, state) => ClinicListPage(
            species: Species.values
                .where((s) => s.code == state.uri.queryParameters['species'])
                .firstOrNull,
          ),
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsPage(),
          routes: [
            GoRoute(
              path: 'consent',
              builder: (context, state) => const ConsentPage(),
            ),
            GoRoute(
              path: 'contributions',
              builder: (context, state) => const ContributionPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The locale for a stored language choice; `null` follows the device.
Locale? localeFor(LanguageChoice choice) => switch (choice) {
  LanguageChoice.system => null,
  LanguageChoice.zhTw => supportedAppLocales.first,
  LanguageChoice.en => const Locale('en'),
};

/// Root widget of the TanCare app. Needs a `ProviderScope` with
/// [databaseProvider] overridden.
class TanCareApp extends ConsumerStatefulWidget {
  /// Creates the root widget.
  const new({super.key, this.initialLocation = '/'});

  /// First route, for tests.
  final String initialLocation;

  @override
  ConsumerState<TanCareApp> createState() => _TanCareAppState();
}

class _TanCareAppState extends ConsumerState<TanCareApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choice = ref.watch(languageProvider).value ?? LanguageChoice.system;
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: tanCareTheme,
      locale: localeFor(choice),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: supportedAppLocales,
      localeListResolutionCallback: resolveAppLocale,
    );
  }
}

/// The app theme. Text size follows the system setting (F0.8 AC3).
final ThemeData tanCareTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3E4A3D)),
);

/// Shown when the encrypted database cannot be opened. The app does not
/// fall back to an unencrypted database (S8).
class DatabaseErrorApp extends StatelessWidget {
  /// Creates the error app.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: tanCareTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: supportedAppLocales,
      localeListResolutionCallback: resolveAppLocale,
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appTitle)),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.databaseOpenError),
            ),
          );
        },
      ),
    );
  }
}
