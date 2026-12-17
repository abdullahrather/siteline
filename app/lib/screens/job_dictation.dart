import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../l10n/app_localizations.dart';
import '../local/sync.dart';
import '../widgets/async_view.dart';
import '../widgets/shell.dart';
import 'job_materials.dart';

typedef DictatedMaterial = sl.JobDictation200ResponseDataMaterialsInner;

/// Records the microphone for dictation. Tests replace it.
abstract class Recorder {
  /// Starts recording; false when the microphone may not be used.
  Future<bool> start();

  /// Stops and returns what was recorded, as a WAV file.
  Future<Uint8List> stop();

  Future<void> cancel();

  /// How loud the microphone is while recording, from 0 (silence) to 1, several times a second.
  Stream<double> get levels;
}

/// Makes a new [Recorder] for each dictation.
final recorderProvider = Provider<Recorder Function()>((ref) => MicRecorder.new);

/// The device's microphone, as 16 kHz mono: what Whisper works with, and small to upload.
class MicRecorder implements Recorder {
  static const _sampleRate = 16000;

  final _recorder = AudioRecorder();
  final _pcm = BytesBuilder(copy: false);
  final _levels = StreamController<double>.broadcast();
  Future<void>? _done;

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) {
      await _recorder.dispose();
      return false;
    }
    final stream = await _recorder.startStream(
      const RecordConfig(encoder: AudioEncoder.pcm16bits, sampleRate: _sampleRate, numChannels: 1),
    );
    _done = stream.forEach((chunk) {
      _pcm.add(chunk);
      _levels.add(loudness(chunk));
    });
    return true;
  }

  @override
  Future<Uint8List> stop() async {
    await _recorder.stop();
    await _done;
    await _recorder.dispose();
    await _levels.close();
    return wav(_pcm.takeBytes(), sampleRate: _sampleRate);
  }

  @override
  Future<void> cancel() async {
    await _recorder.cancel();
    await _recorder.dispose();
    await _levels.close();
  }
}

/// How loud [pcm] (16-bit little-endian samples) is, from 0 to 1: its root mean square, scaled
/// so that speech fills most of the range.
double loudness(Uint8List pcm) {
  final samples = ByteData.sublistView(pcm);
  final count = pcm.length ~/ 2;
  if (count == 0) return 0;
  var sum = 0.0;
  for (var i = 0; i < count; i++) {
    final sample = samples.getInt16(i * 2, Endian.little) / 32768;
    sum += sample * sample;
  }
  return math.min(1, math.sqrt(math.sqrt(sum / count)) * 1.6);
}

/// [pcm] (16-bit little-endian mono samples) as a WAV file.
Uint8List wav(Uint8List pcm, {required int sampleRate}) {
  final header = ByteData(44);
  void text(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      header.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  header.setUint32(4, 36 + pcm.length, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  header.setUint32(16, 16, Endian.little); // size of this part
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little); // bytes per second
  header.setUint16(32, 2, Endian.little); // bytes per sample
  header.setUint16(34, 16, Endian.little); // bits per sample
  text(36, 'data');
  header.setUint32(40, pcm.length, Endian.little);
  return (BytesBuilder(copy: false)
        ..add(header.buffer.asUint8List())
        ..add(pcm))
      .takeBytes();
}

/// Lets a worker say what they did on [job]; the server writes it up as work notes and the
/// materials they mentioned. They check both, then the ones they keep are saved like typed ones.
Future<void> dictate(BuildContext context, WidgetRef ref, Job job) async {
  // A sheet from the bottom on phones, in reach of the thumb; a dialog on wide screens.
  final result = MediaQuery.sizeOf(context).width < wideLayout
      ? await showModalBottomSheet<_Dictated>(
          context: context,
          isDismissible: false,
          enableDrag: false,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => DictationDialog(job: job, sheet: true),
        )
      : await showDialog<_Dictated>(
          context: context,
          barrierDismissible: false,
          builder: (_) => DictationDialog(job: job),
        );
  if (result == null) return;
  final sync = ref.read(syncProvider.notifier);
  if (result.notes != (job.workNotes ?? '')) await sync.writeWorkNotes(job, result.notes);
  for (final material in result.materials) {
    await sync.saveMaterial(
      job,
      description: material.description,
      quantity: material.quantity,
      unit: material.unit,
    );
  }
}

class _Dictated {
  const _Dictated(this.notes, this.materials);

  final String notes;
  final List<DictatedMaterial> materials;
}

enum _Step { listening, writing, checking }

/// Records, sends the recording, and shows what came back to check.
class DictationDialog extends ConsumerStatefulWidget {
  const DictationDialog({super.key, required this.job, this.sheet = false});

  final Job job;

  /// Shown as a bottom sheet rather than a dialog.
  final bool sheet;

  @override
  ConsumerState<DictationDialog> createState() => _DictationDialogState();
}

class _DictationDialogState extends ConsumerState<DictationDialog> {
  late final _recorder = ref.read(recorderProvider)();
  var _step = _Step.listening;
  final _notes = TextEditingController();
  var _materials = <DictatedMaterial>[];
  final _kept = <int>{}; // indexes into [_materials]

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void dispose() {
    if (_step == _Step.listening) unawaited(_recorder.cancel());
    _notes.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (await _recorder.start() || !mounted) return;
    _step = _Step.checking; // nothing left to cancel
    showMessage(context, AppLocalizations.of(context).microphoneNeeded);
    Navigator.of(context).pop();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode == 'de' ? 'de' : 'en';
    setState(() => _step = _Step.writing);
    try {
      final audio = await _recorder.stop();
      final heard = await ref.read(apiProvider).dictate(widget.job.id, language, audio);
      if (!mounted) return;
      final before = widget.job.workNotes ?? '';
      setState(() {
        _step = _Step.checking;
        _notes.text = [
          before,
          heard.workNotes,
        ].where((text) => text.trim().isNotEmpty).join('\n\n');
        _materials = heard.materials;
        _kept.addAll([for (var i = 0; i < heard.materials.length; i++) i]);
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      showMessage(context, switch (error.failure) {
        ApiFailure.invalid => t.nothingHeard,
        ApiFailure.offline => t.offline,
        _ => t.dictationUnavailable,
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final number = quantityFormat(context);

    final content = switch (_step) {
      _Step.listening => _Listening(levels: _recorder.levels),
      _Step.writing => ListTile(
        leading: const SizedBox.square(dimension: 24, child: CircularProgressIndicator()),
        title: Text(t.writingUp),
      ),
      _Step.checking => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _notes,
              minLines: 4,
              maxLines: 10,
              maxLength: 10000,
              decoration: InputDecoration(labelText: t.workDone),
            ),
            if (_materials.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t.materials, style: Theme.of(context).textTheme.titleSmall),
              for (final (i, material) in _materials.indexed)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _kept.contains(i),
                  onChanged: (keep) => setState(() => keep! ? _kept.add(i) : _kept.remove(i)),
                  title: Text(material.description),
                  subtitle: Text(
                    '${number.format(material.quantity)} ${unitLabel(t, material.unit)}',
                  ),
                ),
            ],
          ],
        ),
      ),
    };
    final actions = <Widget>[
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
      if (_step == _Step.listening)
        FilledButton.icon(
          onPressed: _send,
          icon: const Icon(Icons.stop),
          label: Text(t.stopDictating),
        ),
      if (_step == _Step.checking)
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _Dictated(_notes.text, [
              for (final (i, material) in _materials.indexed)
                if (_kept.contains(i)) material,
            ]),
          ),
          child: Text(t.addToJob),
        ),
    ];

    if (!widget.sheet) {
      return AlertDialog(
        title: Text(t.dictate),
        content: SizedBox(width: 500, child: content),
        actions: actions,
      );
    }
    return Padding(
      // Above the keyboard while the notes are edited.
      padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.dictate, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Flexible(child: content),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

/// While recording: a live waveform of the microphone's loudness, the time so far, and a hint.
class _Listening extends StatefulWidget {
  const _Listening({required this.levels});

  final Stream<double> levels;

  @override
  State<_Listening> createState() => _ListeningState();
}

class _ListeningState extends State<_Listening> {
  static const _bars = 32;

  final _heard = List<double>.filled(_bars, 0, growable: true);
  final _since = Stopwatch()..start();
  late final StreamSubscription<double> _levels;
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _levels = widget.levels.listen(
      (level) => setState(
        () => _heard
          ..removeAt(0)
          ..add(level),
      ),
    );
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _levels.cancel();
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final elapsed = _since.elapsed;
    final smooth = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.mic, color: colors.error),
            const SizedBox(width: 8),
            Expanded(child: Text(t.listening, style: theme.textTheme.titleMedium)),
            Text(
              '${elapsed.inMinutes}:${'${elapsed.inSeconds % 60}'.padLeft(2, '0')}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                for (final (i, level) in _heard.indexed)
                  Expanded(
                    child: Center(
                      child: AnimatedContainer(
                        key: ValueKey('level-$i'),
                        duration: smooth,
                        width: 4,
                        height: 4 + level * 52,
                        decoration: BoxDecoration(
                          color: Color.lerp(colors.outlineVariant, colors.primary, level),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(t.dictationHint, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
