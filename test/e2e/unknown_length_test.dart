import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/payload.dart';

void main() {
  late CacheTestHarness h;
  late Uri source;

  setUp(() async {
    h = CacheTestHarness();
    await h.setUp();
    h.origin
      ..supportRanges = false
      ..chunkedTransferEncoding = true;
    source = h.origin.url('/media/transcode.aac');
  });

  tearDown(() => h.tearDown());

  test('a range from the start of an unknown length gets the whole stream',
      () async {
    final gate = Completer<void>();
    h.origin.responseCloseGate = gate;

    final fetched = h.fetch(h.manager.getCacheUrl(source), range: 'bytes=0-');
    Timer(const Duration(milliseconds: 300), gate.complete);
    final res = await fetched;

    expect(res.statusCode, 200);
    expect(res.header('content-range'), isNull);
    expect(Payload.hash(res.body), h.payloadHash);
  });
}
