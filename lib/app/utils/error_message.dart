import 'package:dio/dio.dart';
import 'package:nissay_client/nissay_client.dart';

/// 例外を、利用者にそのまま見せられる文言へ変換する。
///
/// 元の例外やスタックトレースは Developer Details とデバッグログで確認できる。
String describeError(Object error) {
  return switch (error) {
    // サイトが返した文言 (ID・パスワード誤りなど) はそのまま伝える。
    NissayAuthException(:final message) when !message.startsWith('Unexpected response') => message,
    NissayAuthException() => 'ログインできませんでした。ユーザーIDとパスワードを確認してください。',
    NissayException() => 'ニッセイのサイトから想定外の応答がありました。サイトの仕様変更やメンテナンスの可能性があります。',
    DioException(type: DioExceptionType.badResponse, :final response) =>
      'ニッセイのサイトがエラーを返しました (HTTP ${response?.statusCode ?? '不明'})。時間をおいてもう一度お試しください。',
    DioException(:final Object error) when error is NissayException => describeError(error),
    DioException() => '通信に失敗しました。接続を確認してもう一度お試しください。',
    _ => '予期しないエラーが発生しました。',
  };
}
