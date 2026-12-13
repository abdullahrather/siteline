import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../local/database.dart';
import '../local/sync.dart';
import '../widgets/async_view.dart';

/// The job's photos. Workers add photos, offline too; they're uploaded from the outbox.
class JobPhotos extends ConsumerWidget {
  const JobPhotos({super.key, required this.job, required this.worker});

  final Job job;
  final bool worker;

  Future<void> _add(WidgetRef ref, ImageSource source) async {
    final picked = await ref.read(pickPhotoProvider)(source);
    if (picked == null) return;
    await ref.read(syncProvider.notifier).addPhoto(job, await picked.readAsBytes(), picked.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final pending = worker ? ref.watch(pendingFilesProvider(job.id)).value ?? {} : {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.photos),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: job.photos.isEmpty
              ? Text(t.noPhotosYet)
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final photo in job.photos)
                      InkWell(
                        onTap: () => _show(context, ref, photo, pending[photo.id]),
                        child: SizedBox.square(
                          dimension: 96,
                          child: _PhotoImage(photo: photo, pending: pending[photo.id]),
                        ),
                      ),
                  ],
                ),
        ),
        if (worker)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (ImagePicker().supportsImageSource(ImageSource.camera))
                  OutlinedButton.icon(
                    onPressed: () => _add(ref, ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(t.takePhoto),
                  ),
                OutlinedButton.icon(
                  onPressed: () => _add(ref, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(t.choosePhoto),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _show(BuildContext context, WidgetRef ref, Photo photo, Uint8List? pending) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final mine = worker && photo.user.id == ref.read(authProvider).value?.user.id;
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              '${photo.user.name}, '
              '${DateFormat.MMMEd(locale).add_Hm().format(photo.takenAt.toLocal())}',
            ),
            actions: [
              if (mine)
                IconButton(
                  tooltip: t.deletePhoto,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (!await confirmDelete(context, title: t.deletePhoto, name: t.photos)) {
                      return;
                    }
                    await ref.read(syncProvider.notifier).deletePhoto(job, photo);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ],
          ),
          body: InteractiveViewer(
            child: Center(
              child: _PhotoImage(photo: photo, pending: pending, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

/// A photo from the device while it waits to be uploaded, otherwise from the server.
class _PhotoImage extends ConsumerWidget {
  const _PhotoImage({required this.photo, this.pending, this.fit = BoxFit.cover});

  final Photo photo;
  final Uint8List? pending;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pending case final bytes?) return _Image(bytes: bytes, fit: fit, waiting: true);
    return switch (ref.watch(photoBytesProvider(photo.id))) {
      AsyncData(:final value) => _Image(bytes: value, fit: fit),
      AsyncError() => const _Unavailable(),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _Image extends StatelessWidget {
  const _Image({required this.bytes, required this.fit, this.waiting = false});

  final Uint8List bytes;
  final BoxFit fit;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Image.memory(bytes, fit: fit),
        if (waiting)
          Positioned(
            right: 4,
            bottom: 4,
            child: Icon(
              Icons.cloud_upload_outlined,
              size: 18,
              semanticLabel: t.waitingToSend,
              color: Colors.white,
              shadows: const [Shadow(blurRadius: 4)],
            ),
          ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context).notAvailableOffline,
    child: ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.cloud_off_outlined)),
    ),
  );
}

/// The customer's signature. Workers hand over the device to have the job signed.
class JobSignature extends ConsumerWidget {
  const JobSignature({super.key, required this.job, required this.worker});

  final Job job;
  final bool worker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final signature = job.signature;
    final pending = worker
        ? (ref.watch(pendingFilesProvider(job.id)).value ?? {})['signature']
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.signature),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: signature == null
              ? Text(t.notSignedYet)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.signedBy(
                        signature.name,
                        DateFormat.yMMMd(locale).add_Hm().format(signature.signedAt.toLocal()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Ink on white, as on paper, in the dark theme too.
                    Container(
                      height: 120,
                      width: 360,
                      color: Colors.white,
                      child: pending != null
                          ? _Image(bytes: pending, fit: BoxFit.contain, waiting: true)
                          : switch (ref.watch(
                              signatureBytesProvider((jobId: job.id, signedAt: signature.signedAt)),
                            )) {
                              AsyncData(:final value) => Image.memory(value, fit: BoxFit.contain),
                              AsyncError() => const _Unavailable(),
                              _ => const Center(child: CircularProgressIndicator()),
                            },
                    ),
                  ],
                ),
        ),
        if (worker)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final signed = await showDialog<({String name, Uint8List png})>(
                    context: context,
                    builder: (_) => const Dialog.fullscreen(child: SignatureScreen()),
                  );
                  if (signed == null) return;
                  await ref.read(syncProvider.notifier).sign(job, signed.name, signed.png);
                },
                icon: const Icon(Icons.draw_outlined),
                label: Text(signature == null ? t.getSignature : t.signAgain),
              ),
            ),
          ),
      ],
    );
  }
}

/// The customer writes their name and signs with a finger, pen or mouse.
class SignatureScreen extends StatefulWidget {
  const SignatureScreen({super.key});

  @override
  State<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _strokes = <List<Offset>>[];
  bool _missing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _missing = _strokes.isEmpty);
    if (!_form.currentState!.validate() || _missing) return;
    final png = await _png();
    if (mounted) Navigator.pop(context, (name: _name.text.trim(), png: png));
  }

  /// The strokes as a PNG with a clear background, cropped to them, at twice the size on screen.
  Future<Uint8List> _png() async {
    const scale = 2.0;
    final points = _strokes.expand((stroke) => stroke);
    final bounds = points
        .skip(1)
        .fold(Rect.fromPoints(points.first, points.first), (rect, point) {
          return rect.expandToInclude(Rect.fromPoints(point, point));
        })
        .inflate(8);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);
    _SignaturePainter(_strokes, Colors.black).paint(canvas, bounds.size);
    final image = await recorder.endRecording().toImage(
      (bounds.width * scale).ceil(),
      (bounds.height * scale).ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.signature),
        actions: [
          TextButton(
            onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear),
            child: Text(t.clearSignature),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: t.signerName),
                validator: (value) => (value ?? '').trim().isEmpty ? t.nameRequired : null,
              ),
              const SizedBox(height: 16),
              Text(
                _missing ? t.signatureRequired : t.signHere,
                style: _missing ? TextStyle(color: Theme.of(context).colorScheme.error) : null,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      key: const Key('signature-pad'),
                      onPanStart: (details) =>
                          setState(() => _strokes.add([details.localPosition])),
                      onPanUpdate: (details) =>
                          setState(() => _strokes.last.add(details.localPosition)),
                      child: ClipRect(
                        child: CustomPaint(
                          foregroundPainter: _SignaturePainter(_strokes, Colors.black),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Theme.of(context).colorScheme.outline),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes, this.color);

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawPoints(ui.PointMode.points, stroke, paint);
      } else {
        canvas.drawPath(Path()..addPolygon(stroke, false), paint);
      }
    }
  }

  // The strokes list changes in place, so always repaint.
  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}

/// A section's title, with an optional note on the right.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      // The count goes under the title when large text leaves no room beside it.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          children: [
            Text(title, style: theme.titleMedium),
            if (trailing != null) Text(trailing!, style: theme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
