import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nissay_client/src/http/chrome_like_headers_interceptor.dart';
import 'package:test/test.dart';

/// Answers every request with a fixed response, or fails like a broken connection.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter.responding(this._body, {this._statusCode = 200});

  _FakeAdapter.offline() : _body = null, _statusCode = 0;

  final String? _body;
  final int _statusCode;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (_body case final String body) {
      return ResponseBody.fromString(body, _statusCode);
    }
    throw DioException.connectionError(requestOptions: options, reason: 'offline');
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(HttpClientAdapter adapter) => Dio(BaseOptions(validateStatus: (_) => true))..httpClientAdapter = adapter;

void main() {
  group('ChromeLikeHeadersInterceptor.create', () {
    test('uses the latest headers except the connection specific ones', () async {
      final dio = _dio(
        _FakeAdapter.responding(
          jsonEncode({
            'chrome': {
              'user-agent': 'LatestChrome',
              'accept-language': 'ja',
              'host': '127.0.0.1:1234',
              'connection': 'keep-alive',
              'accept-encoding': 'gzip',
            },
            'firefox': {'user-agent': 'Firefox'},
          }),
        ),
      );

      final interceptor = await ChromeLikeHeadersInterceptor.create(dio);
      final options = RequestOptions(path: '/');
      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(interceptor.usesFallback, isFalse);
      expect(options.headers['user-agent'], 'LatestChrome');
      expect(options.headers['accept-language'], 'ja');
      expect(options.headers.keys, isNot(contains('host')));
      expect(options.headers.keys, isNot(contains('connection')));
      expect(options.headers.keys, isNot(contains('accept-encoding')));
    });

    for (final (name, adapter) in [
      ('the request fails', _FakeAdapter.offline()),
      ('the server answers with an error', _FakeAdapter.responding('404: Not Found', statusCode: 404)),
      ('the body is not JSON', _FakeAdapter.responding('<html></html>')),
      ('the body is not a JSON object', _FakeAdapter.responding('[]')),
      ('the chrome entry is missing', _FakeAdapter.responding('{"firefox": {}}')),
      ('a header value is not a string', _FakeAdapter.responding('{"chrome": {"user-agent": 1}}')),
    ]) {
      test('falls back to bundled headers when $name', () async {
        final interceptor = await ChromeLikeHeadersInterceptor.create(_dio(adapter));
        final options = RequestOptions(path: '/');
        interceptor.onRequest(options, RequestInterceptorHandler());

        expect(interceptor.usesFallback, isTrue);
        expect(options.headers['user-agent'], ChromeLikeHeadersInterceptor.fallbackHeaders['user-agent']);
      });
    }
  });

  test('does not override headers set by the request, whatever their case', () async {
    final interceptor = await ChromeLikeHeadersInterceptor.create(_dio(_FakeAdapter.offline()));
    final options = RequestOptions(path: '/', headers: {'User-Agent': 'Custom'});
    interceptor.onRequest(options, RequestInterceptorHandler());

    // dio stores header names in lower case.
    expect(options.headers['user-agent'], 'Custom');
    expect(options.headers['accept-language'], isNotNull);
  });

  test('the bundled headers never contain connection specific ones', () {
    expect(
      ChromeLikeHeadersInterceptor.fallbackHeaders.keys,
      isNot(anyOf(contains('host'), contains('connection'), contains('accept-encoding'))),
    );
  });
}
