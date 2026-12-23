import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late CacheTestHarness h;

  setUp(() async {
    h = CacheTestHarness();
    await h.setUp();
  });

  tearDown(() => h.tearDown());

  test('an HLS playlist is redirected to its source and not cached', () async {
    h.origin.contentType = 'application/vnd.apple.mpegurl';
    final source = h.origin.url('/media/master.m3u8');
    final stream = h.manager.createStream(source);
    final client = HttpClient();

    final request = await client.getUrl(h.manager.getCacheUrl(source));
    request.followRedirects = false;
    final response = await request.close();
    client.close(force: true);

    expect(response.statusCode, HttpStatus.found);
    expect(response.headers.value('location'), '$source');
    expect(stream.cachePosition, 0);
    expect(stream.isDownloading, isFalse);
  });
}
