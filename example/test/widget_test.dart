import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

/// Returns true when [bytes] look like an MP3 stream: either an ID3v2 tag
/// or an MPEG audio frame sync word (0xFF followed by 0xE0 bits set).
bool looksLikeMp3(List<int> bytes) {
  if (bytes.length < 3) return false;
  if (bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33) {
    return true; // "ID3"
  }
  return bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Transformed asset'), findsOneWidget);
    // The asset bytes are loaded asynchronously; pump until the
    // FutureBuilder resolves.
    await tester.pumpAndSettle();
  });

  test('bundled tone.wav asset is transcoded to MP3', () async {
    final data = await rootBundle.load(AssetInfoPage.assetPath);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    expect(bytes, isNotEmpty);
    // The source asset is a RIFF/WAVE file; the transformer replaces it
    // with MP3 at build time while keeping the original asset path.
    expect(
      String.fromCharCodes(bytes.take(4)),
      isNot('RIFF'),
      reason: 'asset was not transformed: still a RIFF container',
    );
    expect(
      looksLikeMp3(bytes),
      isTrue,
      reason: 'asset does not look like MP3 data',
    );
  });

  testWidgets('shows the transformed asset size', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final data = await rootBundle.load(AssetInfoPage.assetPath);
    final byteCount = data.lengthInBytes;

    expect(find.text('Loaded ${AssetInfoPage.assetPath}'), findsOneWidget);
    expect(find.text('$byteCount bytes'), findsOneWidget);
  });
}
