import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'chrome_like_headers_interceptor.freezed.dart';
part 'chrome_like_headers_interceptor.g.dart';

class ChromeLikeHeadersInterceptor extends Interceptor {
  ChromeLikeHeadersInterceptor._(this._headers, {this.usesFallback = false});

  static const latestHeadersUrl =
      'https://raw.githubusercontent.com/fa0311/latest-user-agent/refs/heads/main/header.json';

  static const _ignoredRemoteHeaders = <String>{
    'accept-encoding',
    'connection',
    'host',
  };

  final Map<String, String> _headers;

  /// Used when the latest headers cannot be fetched, so that a GitHub outage or
  /// a change in the remote file does not make the whole client unusable.
  static const fallbackHeaders = <String, String>{
    'accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/jxl,image/avif,image/webp,image/apng,*/*;q=0.8,'
        'application/signed-exchange;v=b3;q=0.7',
    'accept-language': 'en-US,en;q=0.9',
    'sec-ch-ua': '"Chromium";v="159", "Not/A)Brand";v="8"',
    'sec-ch-ua-mobile': '?0',
    'sec-ch-ua-platform': '"Windows"',
    'sec-fetch-dest': 'document',
    'sec-fetch-mode': 'navigate',
    'sec-fetch-site': 'none',
    'sec-fetch-user': '?1',
    'upgrade-insecure-requests': '1',
    'user-agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/159.0.0.0 Safari/537.36',
  };

  /// Whether [fallbackHeaders] are in use because the latest ones were unavailable.
  final bool usesFallback;

  static Future<ChromeLikeHeadersInterceptor> create(Dio dio) async {
    try {
      final response = await dio.getUri<String>(
        Uri.parse(latestHeadersUrl),
        options: Options(responseType: ResponseType.plain),
      );
      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        throw FormatException('Remote header response status was $statusCode.');
      }

      final json = jsonDecode(response.data ?? '');
      // Checked here because `fromJson` would fail with a TypeError on an unexpected shape.
      final chrome = json is Map<String, dynamic> ? json['chrome'] : null;
      if (json is! Map<String, dynamic> || chrome is! Map || chrome.values.any((value) => value is! String)) {
        throw const FormatException('Remote header response did not have the expected shape.');
      }
      final latestHeaders = LatestHeadersResponse.fromJson(json);
      return ChromeLikeHeadersInterceptor._({
        for (final entry in latestHeaders.chrome.entries)
          if (!_ignoredRemoteHeaders.contains(entry.key)) entry.key: entry.value,
      });
    } on Exception {
      return ChromeLikeHeadersInterceptor._(fallbackHeaders, usesFallback: true);
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    for (final entry in _headers.entries) {
      if (!_hasHeader(options, entry.key)) {
        options.headers[entry.key] = entry.value;
      }
    }

    handler.next(options);
  }

  bool _hasHeader(RequestOptions options, String key) {
    return options.headers.keys.any(
      (existingKey) => existingKey.toLowerCase() == key.toLowerCase(),
    );
  }
}

@freezed
abstract class LatestHeadersResponse with _$LatestHeadersResponse {
  const factory LatestHeadersResponse({
    required Map<String, String> chrome,
  }) = _LatestHeadersResponse;

  factory LatestHeadersResponse.fromJson(Map<String, dynamic> json) => _$LatestHeadersResponseFromJson(json);
}
