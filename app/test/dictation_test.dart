import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';
import 'package:siteline/screens/job_dictation.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  late AppDatabase database;

  setUp(() {
    server = FakeServer()
      ..dictation = {
        'transcript': 'Fitted the new board, used two breakers. The cover is still missing.',
        'work_notes': 'We fitted the new board.\n\nThe cover is still missing.',
        'materials': [
          {'description': 'Circuit breaker', 'quantity': 2, 'unit': 'piece'},
          {'description': 'Cable', 'quantity': 1.5, 'unit': 'metre'},
        ],
      };
    database = memoryDatabase();
  });

  Future<void> openFuseJob(WidgetTester tester) async {
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
  }

  Future<void> tapDictate(WidgetTester tester) async {
    final dictate = find.widgetWithText(OutlinedButton, 'Dictate');
    await tester.scrollUntilVisible(dictate, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(dictate);
    await tester.pumpAndSettle();
  }

  Iterable<http.Request> posted(String path) =>
      server.requests.where((request) => request.method == 'POST' && request.url.path == path);

  Iterable<Map<String, dynamic>> put(String prefix) => server.requests
      .where((request) => request.method == 'PUT' && request.url.path.startsWith(prefix))
      .map((request) => jsonDecode(request.body) as Map<String, dynamic>);

  test('wraps the recorded samples in a WAV header', () {
    final file = wav(Uint8List.fromList([1, 0, 2, 0]), sampleRate: 16000);
    final header = ByteData.sublistView(file);

    expect(ascii.decode(file.sublist(0, 4)), 'RIFF');
    expect(header.getUint32(4, Endian.little), 40);
    expect(ascii.decode(file.sublist(8, 16)), 'WAVEfmt ');
    expect(header.getUint16(20, Endian.little), 1); // PCM
    expect(header.getUint16(22, Endian.little), 1); // mono
    expect(header.getUint32(24, Endian.little), 16000);
    expect(header.getUint32(28, Endian.little), 32000);
    expect(header.getUint16(34, Endian.little), 16);
    expect(ascii.decode(file.sublist(36, 40)), 'data');
    expect(header.getUint32(40, Endian.little), 4);
    expect(file.sublist(44), [1, 0, 2, 0]);
  });

  appTest('lets a worker dictate, check the result, and keep what they want', (tester) async {
    server.jobs.first['work_notes'] = 'Switched off the mains.';
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openFuseJob(tester);

    await tapDictate(tester);
    expect(server.recorder.recording, isTrue);
    expect(find.text('Listening…'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();

    final sent = posted('/api/jobs/job-fuse/dictation').single;
    final form = latin1.decode(sent.bodyBytes);
    expect(form, contains('name="language"\r\n\r\nen'));
    expect(form, contains('filename="dictation.wav"'));
    expect(form, contains('RIFF-fake-recording'));

    // The new notes come after what was already written; every material starts ticked.
    final notes = tester.widget<TextField>(find.byType(TextField)).controller!.text;
    expect(
      notes,
      'Switched off the mains.\n\nWe fitted the new board.\n\nThe cover is still missing.',
    );
    expect(find.text('Circuit breaker'), findsOneWidget);
    expect(find.text('2 pcs'), findsOneWidget);
    await tester.tap(find.text('Cable'));
    await tester.enterText(find.byType(TextField), 'We fitted the new board.');
    await tester.tap(find.widgetWithText(FilledButton, 'Add to job'));
    await tester.pump(SyncController.interval);
    await tester.pumpAndSettle();

    expect(put('/api/jobs/job-fuse/work-notes').single['work_notes'], 'We fitted the new board.');
    final material = put('/api/materials/').single;
    expect(material['description'], 'Circuit breaker');
    expect(material['quantity'], 2);
    expect(material['unit'], 'piece');
    expect(find.text('We fitted the new board.'), findsOneWidget);
  });

  appTest('asks for German notes when the app is in German', (tester) async {
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-2',
      locale: const Locale('de'),
      database: database,
    );
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();

    final dictate = find.widgetWithText(OutlinedButton, 'Diktieren');
    await tester.scrollUntilVisible(dictate, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(dictate);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Fertig'));
    await tester.pumpAndSettle();

    final form = latin1.decode(posted('/api/jobs/job-fuse/dictation').single.bodyBytes);
    expect(form, contains('name="language"\r\n\r\nde'));
  });

  appTest('saves nothing when the worker cancels', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openFuseJob(tester);

    await tapDictate(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(server.recorder.cancelled, isTrue);
    expect(posted('/api/jobs/job-fuse/dictation'), isEmpty);

    await tapDictate(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pump(SyncController.interval);
    await tester.pumpAndSettle();

    expect(put('/api/jobs/'), isEmpty);
    expect(put('/api/materials/'), isEmpty);
  });

  test('measures how loud the microphone is, from 0 to 1', () {
    Uint8List samples(int value) {
      final data = ByteData(200);
      for (var i = 0; i < 100; i++) {
        data.setInt16(i * 2, i.isEven ? value : -value, Endian.little);
      }
      return data.buffer.asUint8List();
    }

    expect(loudness(samples(0)), 0);
    expect(loudness(samples(32767)), 1);
    final speech = loudness(samples(3000));
    expect(speech, greaterThan(0.4));
    expect(speech, lessThan(1));
    expect(loudness(Uint8List(0)), 0);
  });

  appTest('listens in a sheet on phones, with a waveform that follows the voice', (tester) async {
    await pumpSignedIn(
      tester,
      server,
      worker: true,
      database: database,
      size: const Size(400, 800),
    );
    await openFuseJob(tester);
    await tapDictate(tester);

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('0:00'), findsOneWidget);
    final newest = find.byKey(const ValueKey('level-31'));
    expect(tester.getSize(newest).height, 4);

    server.recorder.loudness.add(1);
    await tester.pumpAndSettle();
    expect(tester.getSize(newest).height, 56);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Add to job'), findsOneWidget);
  });

  appTest('says when the microphone may not be used', (tester) async {
    server.recorder.allowed = false;
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openFuseJob(tester);

    await tapDictate(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.text('Siteline needs the microphone to dictate. Allow it in your settings.'),
      findsOneWidget,
    );
  });

  for (final (answer, message) in [
    (
      http.Response(
        jsonEncode({
          'message': 'Nothing could be heard.',
          'errors': {
            'audio': ['Nothing could be heard.'],
          },
        }),
        422,
      ),
      'Nothing could be heard. Try again closer to the microphone.',
    ),
    (
      http.Response('{"message": "Dictation is not available right now."}', 503),
      "Dictation isn't available right now. Try again later, or type the notes.",
    ),
  ]) {
    appTest('explains a ${answer.statusCode} from the server', (tester) async {
      server.answers['POST /api/jobs/job-fuse/dictation'] = answer;
      await pumpSignedIn(tester, server, worker: true, database: database);
      await openFuseJob(tester);

      await tapDictate(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(message), findsOneWidget);
    });
  }

  appTest('offers dictation only to workers, and only when the server can do it', (tester) async {
    await pumpSignedIn(tester, server, database: database);
    await openFuseJob(tester);
    expect(find.text('Dictate', skipOffstage: false), findsNothing);

    server.dictation = null;
    await pumpSignedIn(tester, server, worker: true, database: memoryDatabase());
    await openFuseJob(tester);
    expect(find.text('Write what was done', skipOffstage: false), findsOneWidget);
    expect(find.text('Dictate', skipOffstage: false), findsNothing);
  });
}
