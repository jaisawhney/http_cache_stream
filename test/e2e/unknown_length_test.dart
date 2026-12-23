import 'dart:async';
import 'dart:io';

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

  test('a stream of unknown length that stops early is an error', () async {
    final gate = Completer<void>();
    h.origin
      ..responseBodyGate = gate
      ..responseBodyGateAfterBytes = 64 * 1024;
    final stream = h.manager.createStream(source);

    final fetched = h.fetch(h.manager.getCacheUrl(source));
    Timer(const Duration(milliseconds: 300), () => stream.dispose(force: true));

    await expectLater(fetched, throwsA(isA<HttpException>()));
    gate.complete();
  });

  test('a dropped download without range support carries on where it was',
      () async {
    h.origin.dropAfterBytes = 100 * 1000;

    final res = await h.fetch(h.manager.getCacheUrl(source));

    expect(Payload.hash(res.body), h.payloadHash);
    expect(h.origin.rangeHeaders, [null, null]);
  });
}
