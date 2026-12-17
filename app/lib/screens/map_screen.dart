import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../local/database.dart';
import '../widgets/async_view.dart';
import 'jobs_screen.dart';

/// Makes the layer of map tiles from OpenStreetMap. Tests replace it, as they have no network.
///
/// A new layer for each map: a map closing closes its layer's tile downloads too.
final mapTilesProvider = Provider<Widget Function()>(
  (ref) =>
      () => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.abdullahrather.siteline',
      ),
);

/// The day's jobs on a map, numbered in the order they start. Workers see their own jobs,
/// from the device; the map itself needs a connection.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late DateTime _day = _dayOf(ref.read(clockProvider)());

  static DateTime _dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final managesWork = ref.watch(authProvider).value?.managesWork ?? false;
    final monday = weekStart(_day);
    final week = managesWork
        ? ref.watch(weekJobsProvider(monday))
        : ref.watch(localWeekJobsProvider(monday));
    final jobs = week.whenData(
      (jobs) => [
        for (final job in jobs)
          if (job.startsAt case final start? when _dayOf(start.toLocal()) == _day) job,
      ]..sort((a, b) => a.startsAt!.compareTo(b.startsAt!)),
    );
    void move(int days) => setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMEd(locale).format(_day)),
        actions: [
          IconButton(
            tooltip: t.previousDay,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => move(-1),
          ),
          IconButton(
            tooltip: t.nextDay,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => move(1),
          ),
        ],
      ),
      body: AsyncView(
        value: jobs,
        onRetry: () =>
            ref.invalidate(managesWork ? weekJobsProvider(monday) : localWeekJobsProvider(monday)),
        builder: (jobs) => _DayMap(key: ValueKey(_day), jobs: jobs),
      ),
    );
  }
}

class _DayMap extends ConsumerWidget {
  const _DayMap({super.key, required this.jobs});

  final List<Job> jobs;

  static LatLng? _place(Job job) => switch ((job.site.latitude, job.site.longitude)) {
    (final num latitude, final num longitude) => LatLng(latitude.toDouble(), longitude.toDouble()),
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final places = [for (final job in jobs) ?_place(job)];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            // Without places, Germany, where Siteline starts.
            initialCenter: const LatLng(51.2, 10.4),
            initialZoom: 5,
            initialCameraFit: places.isEmpty
                ? null
                : CameraFit.coordinates(
                    coordinates: places,
                    // Room at the bottom for the list of stops over the map.
                    padding: const EdgeInsets.fromLTRB(48, 48, 48, 260),
                    maxZoom: 15,
                  ),
          ),
          children: [
            ref.watch(mapTilesProvider)(),
            // The order of the day, stop to stop (as the crow flies, not the road).
            if (places.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: places,
                    color: colors.primary,
                    strokeWidth: 4,
                    pattern: StrokePattern.dotted(spacingFactor: 1.6),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (final (index, job) in jobs.indexed)
                  if (_place(job) case final place?)
                    Marker(
                      point: place,
                      // A 36 px pin inside a 48 px area that takes the tap, the size a finger needs.
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.push('/jobs/${job.id}'),
                        child: Center(
                          child: _Pin(number: index + 1, label: job.title),
                        ),
                      ),
                    ),
              ],
            ),
            // At the top, as the stops sheet covers the bottom; the licence needs it seen.
            SimpleAttributionLayer.singleLink(
              text: '© OpenStreetMap contributors',
              alignment: Alignment.topRight,
            ),
          ],
        ),
        // The day's stops, in a sheet that pulls up over the map.
        DraggableScrollableSheet(
          initialChildSize: jobs.isEmpty ? 0.16 : 0.32,
          minChildSize: 0.12,
          maxChildSize: 0.8,
          builder: (context, controller) => Material(
            color: colors.surfaceContainerLow,
            elevation: 3,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (jobs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(t.noJobsThisDay),
                  )
                else
                  for (final (index, job) in jobs.indexed)
                    ListTile(
                      leading: _Pin(number: index + 1, muted: _place(job) == null),
                      title: Text(job.title),
                      subtitle: Text(
                        [
                          timeRange(context, job).replaceAll('\n', ' – '),
                          '${job.site.street}, ${job.site.city}',
                          if (_place(job) == null) t.notOnTheMap,
                        ].join(' · '),
                      ),
                      onTap: () => context.push('/jobs/${job.id}'),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A stop's number in the brand colour, ringed so it stands out on any map.
class _Pin extends StatelessWidget {
  const _Pin({required this.number, this.label, this.muted = false});

  final int number;

  /// What screen readers say instead of the number.
  final String? label;

  /// For a stop that isn't on the map.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: muted ? colors.surfaceContainerHighest : colors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Center(
          child: Text(
            '$number',
            semanticsLabel: label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: muted ? colors.onSurfaceVariant : colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
