import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nissay_401k/app/utils/error_message.dart';
import 'package:nissay_client/nissay_client.dart';

void main() {
  final request = RequestOptions(path: '/');

  test('サイトが返したログインエラーはそのまま伝える', () {
    expect(describeError(NissayAuthException('ユーザーIDまたはパスワードが違います')), 'ユーザーIDまたはパスワードが違います');
  });

  test('内部向けの英語メッセージは見せない', () {
    expect(
      describeError(NissayAuthException('Unexpected response URI: /login')),
      allOf(contains('ログインできませんでした'), isNot(contains('Unexpected'))),
    );
    expect(
      describeError(NissayException('Element not found: #total')),
      allOf(contains('想定外の応答'), isNot(contains('Element not found'))),
    );
  });

  test('通信エラーは接続の確認を促す', () {
    expect(
      describeError(DioException.connectionError(requestOptions: request, reason: 'offline')),
      contains('通信に失敗しました'),
    );
    expect(
      describeError(DioException.receiveTimeout(timeout: const Duration(seconds: 1), requestOptions: request)),
      contains('通信に失敗しました'),
    );
  });

  test('サーバーエラーは HTTP ステータスを添える', () {
    final error = DioException.badResponse(
      statusCode: 503,
      requestOptions: request,
      response: Response<void>(requestOptions: request, statusCode: 503),
    );
    expect(describeError(error), contains('HTTP 503'));
  });

  test('インターセプター内で起きた解析エラーは中身で判定する', () {
    final error = DioException(requestOptions: request, error: NissayException('Document has no body'));
    expect(describeError(error), contains('想定外の応答'));
  });

  test('それ以外は例外の中身を出さない', () {
    expect(describeError(StateError('secret detail')), '予期しないエラーが発生しました。');
  });
}
