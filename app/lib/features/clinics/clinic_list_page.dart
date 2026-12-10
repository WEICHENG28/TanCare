import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/clinics.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/features/alerts/alert_widgets.dart'
    show openUrlProvider;
import 'package:tancare/features/clinics/clinic_labels.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Where clinic-data corrections go (F0.6 AC4): a public issue form that
/// receives only the clinic's id and name, never anything about the pet.
const String clinicReportUrl =
    'https://github.com/WEICHENG28/TanCare/issues/new';

/// The report-a-mistake link for [clinic].
Uri clinicReportUri(Clinic clinic) => Uri.parse(clinicReportUrl).replace(
  queryParameters: {
    'template': 'clinic_correction.yml',
    'title': '[醫院資料] ${clinic.name}',
    'clinic_id': clinic.id,
  },
);

/// Directions to [clinic] in the phone's map app.
Uri clinicMapUri(Clinic clinic) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': '${clinic.name} ${clinic.address}'},
);

/// A `tel:` link for [clinic].
Uri clinicPhoneUri(Clinic clinic) =>
    Uri(scheme: 'tel', path: clinic.phone.replaceAll('-', ''));

/// Opens [uri] outside the app; says so when it cannot.
Future<void> openExternal(BuildContext context, WidgetRef ref, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).clinicOpenError;
  var opened = false;
  try {
    opened = await ref.read(openUrlProvider)(uri);
  } on Object {
    opened = false;
  }
  if (!opened) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Clinics that see [species] in [county], night-emergency ones first.
List<Clinic> matchingClinics(
  List<Clinic> clinics, {
  Species? species,
  String? county,
  bool nightOnly = false,
}) =>
    [
      for (final c in clinics)
        if ((species == null || c.sees(species)) &&
            (county == null || c.county == county) &&
            (!nightOnly || (c.emergencyNight ?? false)))
          c,
    ]..sort((a, b) {
      final night = _nightRank(a).compareTo(_nightRank(b));
      if (night != 0) return night;
      final county =
          clinicCounties.indexOf(a.county) - clinicCounties.indexOf(b.county);
      return county != 0 ? county : a.name.compareTo(b.name);
    });

int _nightRank(Clinic c) => switch (c.emergencyNight) {
  true => 0,
  null => 1,
  false => 2,
};

/// The clinic list with filters (F0.6 AC2).
class ClinicListPage extends ConsumerStatefulWidget {
  /// Creates the page, filtered to [species] when given.
  const new({super.key, this.species});

  /// Species to filter by first.
  final Species? species;

  @override
  ConsumerState<ClinicListPage> createState() => _ClinicListPageState();
}

class _ClinicListPageState extends ConsumerState<ClinicListPage> {
  late Species? _species = widget.species;
  bool _nightOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(clinicListProvider);
    final county = ref.watch(clinicCountyProvider).value;
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clinicsTitle)),
      body: switch (list) {
        AsyncData(value: final ClinicList clinicList) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.clinicsIntro),
            const SizedBox(height: 4),
            Text(
              l10n.clinicsDataDate(
                dates.formatMediumDate(clinicList.updatedAt),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _filters(l10n, county),
            const SizedBox(height: 8),
            ..._results(l10n, clinicList, county),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => openMapSearch(context, ref, _species),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.clinicsMapSearch),
            ),
          ],
        ),
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        _ => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.clinicsUnavailable),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => openMapSearch(context, ref, _species),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.clinicsMapSearch),
            ),
          ],
        ),
      },
    );
  }

  Widget _filters(AppLocalizations l10n, String? county) => Wrap(
    spacing: 12,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      DropdownMenu<Species?>(
        key: const Key('clinic-species'),
        label: Text(l10n.clinicsFilterSpecies),
        initialSelection: _species,
        onSelected: (value) => setState(() => _species = value),
        dropdownMenuEntries: [
          DropdownMenuEntry(value: null, label: l10n.clinicsFilterAllSpecies),
          for (final s in Species.values)
            if (s != Species.other)
              DropdownMenuEntry(value: s, label: l10n.species(s)),
        ],
      ),
      DropdownMenu<String?>(
        key: ValueKey('clinic-county-$county'),
        label: Text(l10n.clinicsFilterCounty),
        initialSelection: county,
        menuHeight: 400,
        onSelected: (value) =>
            ref.read(settingsRepositoryProvider).setClinicCounty(value),
        dropdownMenuEntries: [
          DropdownMenuEntry(value: null, label: l10n.clinicsFilterAllCounties),
          for (final c in clinicCounties)
            DropdownMenuEntry(value: c, label: l10n.county(c)),
        ],
      ),
      FilterChip(
        label: Text(l10n.clinicsFilterNight),
        selected: _nightOnly,
        onSelected: (value) => setState(() => _nightOnly = value),
      ),
    ],
  );

  List<Widget> _results(
    AppLocalizations l10n,
    ClinicList list,
    String? county,
  ) {
    final clinics = matchingClinics(
      list.clinics,
      species: _species,
      county: county,
      nightOnly: _nightOnly,
    );
    if (clinics.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(_nightOnly ? l10n.clinicsEmptyNight : l10n.clinicsEmpty),
        ),
      ];
    }
    return [for (final c in clinics) ClinicCard(clinic: c)];
  }
}

/// One clinic, with call, directions, source and report buttons.
class ClinicCard extends ConsumerWidget {
  /// Creates the card.
  const new({required this.clinic, super.key});

  /// The clinic.
  final Clinic clinic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final status = clinic.openAt(ref.watch(idClockProvider).now());
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(clinic.name, style: text.titleMedium),
            if (clinic.pendingConfirmation)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Chip(
                  avatar: const Icon(Icons.info_outline, size: 18),
                  label: Text(l10n.clinicPending),
                ),
              ),
            const SizedBox(height: 8),
            Text('${l10n.county(clinic.county)} ${clinic.address}'),
            const SizedBox(height: 4),
            Text(switch (status) {
              OpenStatus.open => l10n.clinicOpenNow,
              OpenStatus.closed => l10n.clinicClosedNow,
              OpenStatus.unknown => l10n.clinicHoursUnknown,
            }, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
            if (clinic.hoursText case final hours?)
              Text(l10n.clinicHours(hours)),
            const SizedBox(height: 4),
            Text(switch (clinic.emergencyNight) {
              true => l10n.clinicNightYes,
              false => l10n.clinicNightNo,
              null => l10n.clinicNightUnknown,
            }),
            if (clinic.emergencyNote case final note?)
              Text(note, style: text.bodySmall),
            if (clinic.note case final note?) Text(note, style: text.bodySmall),
            const SizedBox(height: 4),
            Text(
              l10n.clinicSpecies(
                clinic.speciesSeen.map(l10n.clinicSpeciesName).join('、'),
              ),
              style: text.bodySmall,
            ),
            Text(
              l10n.clinicVerified(
                dates.formatMediumDate(clinic.lastVerifiedAt),
              ),
              style: text.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.icon(
                  onPressed: () =>
                      openExternal(context, ref, clinicPhoneUri(clinic)),
                  icon: const Icon(Icons.call),
                  label: Text('${l10n.clinicCall} ${clinic.phone}'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      openExternal(context, ref, clinicMapUri(clinic)),
                  icon: const Icon(Icons.directions),
                  label: Text(l10n.clinicNavigate),
                ),
                TextButton(
                  onPressed: () => openExternal(
                    context,
                    ref,
                    Uri.parse(clinic.sourceUrls.first),
                  ),
                  child: Text(l10n.clinicSource),
                ),
                TextButton(
                  onPressed: () =>
                      openExternal(context, ref, clinicReportUri(clinic)),
                  child: Text(l10n.clinicReport),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// On the emergency warning (F0.4 AC2): clinics in the owner's area that
/// see [species], with one-tap calling, and a way to the full list.
class EmergencyClinics extends ConsumerWidget {
  /// Creates the section.
  const new({required this.species, super.key});

  /// The pet's species.
  final Species species;

  /// At most this many clinics are shown on the warning.
  static const int shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final county = ref.watch(clinicCountyProvider).value;
    final clinics = ref.watch(clinicListProvider).value?.clinics ?? const [];
    final speciesName = l10n.species(species);
    final children = <Widget>[];
    if (county == null) {
      children.add(Text(l10n.emergencyClinicsPickCounty));
    } else {
      final found = matchingClinics(clinics, species: species, county: county);
      children.add(
        Text(
          found.isEmpty
              ? l10n.emergencyClinicsNone(l10n.county(county), speciesName)
              : l10n.emergencyClinicsTitle(l10n.county(county), speciesName),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
      for (final c in found.take(shown)) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton.icon(
              onPressed: () => openExternal(context, ref, clinicPhoneUri(c)),
              icon: const Icon(Icons.call),
              label: Text('${c.name} ${c.phone}'),
            ),
          ),
        );
      }
    }
    children.add(
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: OutlinedButton.icon(
          onPressed: () => context.push('/clinics?species=${species.code}'),
          icon: const Icon(Icons.local_hospital_outlined),
          label: Text(l10n.emergencyAllClinics),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// Opens a map search for exotic-pet clinics, for areas the list does not
/// cover yet. Sends only the species name and fixed words, never personal
/// data.
Future<void> openMapSearch(
  BuildContext context,
  WidgetRef ref,
  Species? species,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final query = l10n
      .clinicSearchQuery(species == null ? '' : l10n.species(species))
      .trim();
  final uri = Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
  });
  var opened = false;
  try {
    opened = await ref.read(openUrlProvider)(uri);
  } on Object {
    opened = false;
  }
  if (!opened) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.emergencyMapError)));
  }
}
