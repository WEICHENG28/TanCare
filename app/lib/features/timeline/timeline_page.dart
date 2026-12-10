import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/photo_picker.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/timeline_repository.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// A photo's bytes, for thumbnails.
final FutureProviderFamily<PhotoRow?, String> photoProvider =
    FutureProvider.family<PhotoRow?, String>(
      (ref, id) => ref.watch(visitRepositoryProvider).photo(id),
    );

/// A pet's timeline (F0.5 AC1): check-ins, photos, alerts, red-flag checks
/// and vet visits, newest first, grouped by day.
class TimelinePage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.petId, super.key});

  /// The pet.
  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(petId)).value;
    final events = ref.watch(timelineProvider(petId));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timelineTitle(pet?.name ?? '')),
        actions: [
          IconButton(
            tooltip: l10n.summaryAction,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => context.push('/pets/$petId/summary'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/pets/$petId/visits/new'),
        icon: const Icon(Icons.local_hospital_outlined),
        label: Text(l10n.addVisit),
      ),
      body: switch (events) {
        AsyncData(:final value) => _list(context, ref, l10n, value),
        AsyncError() => Center(child: Text(l10n.timelineEmpty)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<TimelineEvent> events,
  ) {
    final dates = MaterialLocalizations.of(context);
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => addStandalonePhoto(context, ref, petId),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.addPhoto),
            ),
          ],
        ),
      ),
    ];
    if (events.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.timelineEmpty),
        ),
      );
    }
    DateTime? day;
    for (final event in events) {
      final local = event.at.toLocal();
      final thisDay = DateTime(local.year, local.month, local.day);
      if (thisDay != day) {
        day = thisDay;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(
                dates.formatFullDate(thisDay),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        );
      }
      children.add(_tile(context, l10n, event));
    }
    children.add(const SizedBox(height: 88));
    return ListView(children: children);
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations l10n,
    TimelineEvent event,
  ) {
    final time = TimeOfDay.fromDateTime(event.at.toLocal()).format(context);
    return switch (event) {
      CheckInEvent(:final row, :final observations) => ListTile(
        leading: const Icon(Icons.fact_check_outlined),
        title: Text(l10n.timelineCheckIn),
        subtitle: Text(
          [
            time,
            l10n.timelineCheckInDetail(observations.length),
            if (row.isBackfilled) l10n.timelineBackfilled,
          ].join(' · '),
        ),
      ),
      AlertEvent(:final row) => ListTile(
        leading: const Icon(Icons.notifications_active_outlined),
        title: Text(l10n.timelineAlert(_levelText(l10n, row.level))),
        subtitle: Text(time),
      ),
      TriageEvent(:final row) => ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: Text(l10n.timelineTriage(_levelText(l10n, row.resultLevel))),
        subtitle: Text(time),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/pets/$petId/triage/${row.id}'),
      ),
      VisitEvent(:final row, :final photoIds, :final medicationCount) =>
        ListTile(
          leading: const Icon(Icons.local_hospital_outlined),
          title: Text([l10n.timelineVisit, ?row.clinicName].join('：')),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (row.reason case final reason?) Text(reason),
              Text(l10n.timelineVisitDetail(photoIds.length, medicationCount)),
              if (photoIds.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 4,
                    children: [
                      for (final id in photoIds.take(4))
                        PhotoThumbnail(photoId: id, size: 56),
                    ],
                  ),
                ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/pets/$petId/visits/${row.id}'),
        ),
      PhotoEvent(:final id, :final caption) => ListTile(
        leading: PhotoThumbnail(photoId: id, size: 56),
        title: Text(caption ?? l10n.timelinePhoto),
        subtitle: Text(time),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/pets/$petId/photos/$id'),
      ),
    };
  }
}

String _levelText(AppLocalizations l10n, String code) => switch (code) {
  'monitor' => l10n.timelineNoRedFlags,
  'unable' => l10n.timelineUnable,
  _ => l10n.level(
    TriageLevel.values.firstWhere(
      (l) => l.name == code,
      orElse: () => TriageLevel.urgent,
    ),
  ),
};

/// A square thumbnail of a stored photo.
class PhotoThumbnail extends ConsumerWidget {
  /// Creates the thumbnail.
  const new({required this.photoId, this.size = 72, super.key});

  /// The photo.
  final String photoId;

  /// Side length.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(photoProvider(photoId)).value;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: size,
        child: photo == null
            ? ColoredBox(color: Theme.of(context).colorScheme.surfaceContainer)
            : Image.memory(
                photo.bytes,
                fit: BoxFit.cover,
                cacheWidth: (size * ratio).round(),
                semanticLabel: photo.caption,
              ),
      ),
    );
  }
}

/// Asks camera or gallery, then stores a photo that is not part of a
/// visit.
Future<void> addStandalonePhoto(
  BuildContext context,
  WidgetRef ref,
  String petId,
) async {
  final source = await choosePhotoSource(context);
  if (source == null) return;
  final photo = await ref.read(photoPickerProvider).pick(source);
  if (photo == null) return;
  await ref.read(visitRepositoryProvider).addPhoto(petId, photo);
}

/// Asks whether to take a photo or pick one.
Future<PhotoSource?> choosePhotoSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoCamera),
            onTap: () => Navigator.pop(context, PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoGallery),
            onTap: () => Navigator.pop(context, PhotoSource.gallery),
          ),
        ],
      ),
    ),
  );
}
