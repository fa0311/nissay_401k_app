import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show Override;
import 'package:nissay_401k/app/models/nissay_dashboard_model.dart';
import 'package:nissay_401k/app/pages/dashboard/dashboard_page.dart';
import 'package:nissay_401k/app/pages/splash/splash_page.dart';
import 'package:nissay_401k/app/providers/dashboard_cache_provider.dart';
import 'package:nissay_401k/app/providers/github_release_provider.dart';
import 'package:nissay_401k/app/providers/nissay_dashboard_provider.dart';
import 'package:nissay_401k/app/providers/package_info.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

void main() {
  final mock = NissayDashboard.mock();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('DashboardCache', () {
    test('保存した内容を次回の起動で読み出せる', () async {
      final first = ProviderContainer.test();
      expect(await first.read(dashboardCacheProvider.future), isNull);
      await first.read(dashboardCacheProvider.notifier).save(mock);
      expect(first.read(dashboardCacheProvider).value, mock);

      final second = ProviderContainer.test();
      expect(await second.read(dashboardCacheProvider.future), mock);
    });

    test('消去すると読み出せなくなる', () async {
      final container = ProviderContainer.test();
      await container.read(dashboardCacheProvider.notifier).save(mock);
      await container.read(dashboardCacheProvider.notifier).clear();
      expect(await ProviderContainer.test().read(dashboardCacheProvider.future), isNull);
    });

    test('壊れたキャッシュは捨てる', () async {
      FlutterSecureStorage.setMockInitialValues({'dashboard_cache_v1': '{"userName": 1}'});
      expect(await ProviderContainer.test().read(dashboardCacheProvider.future), isNull);
      expect(await const FlutterSecureStorage().read(key: 'dashboard_cache_v1'), isNull);
    });
  });

  group('前回データの表示', () {
    Future<void> pump(WidgetTester tester, Widget page, {List<Override> overrides = const []}) async {
      tester.view
        ..physicalSize = const Size(1080, 6000)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            dashboardCacheProvider.overrideWithBuild((_, _) => mock),
            githubLatestVersionProvider.overrideWith((_) => Version(0, 0, 1)),
            packageInfoProvider.overrideWithValue(
              PackageInfo(appName: 'nissay', packageName: 'nissay', version: '0.0.6', buildNumber: '6'),
            ),
            ...overrides,
          ],
          // アプリ本体と同じく、日本語ロケールの日付書式を読み込ませる。
          child: MaterialApp(
            home: page,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ja', 'JP')],
          ),
        ),
      );
      // 更新中のインジケーターが回り続けるため、落ち着くまでは待たない。
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('取得中は前回のデータを更新中の案内つきで表示する', (tester) async {
      final pending = Completer<NissayDashboard>();
      await pump(
        tester,
        const DashboardPage(),
        overrides: [nissayDashboardProvider.overrideWith((_) => pending.future)],
      );

      expect(find.text('最新の情報を確認しています'), findsOneWidget);
      expect(find.textContaining('2026/04/12 09:30 時点'), findsOneWidget);
      expect(find.textContaining('DCニッセイ外国株式インデックス'), findsWidgets);
      expect(find.text('再試行'), findsNothing);
    });

    testWidgets('取得に失敗しても前回のデータを残し、理由と再試行を出す', (tester) async {
      await pump(
        tester,
        const DashboardPage(),
        overrides: [
          nissayDashboardProvider.overrideWith(
            (_) => throw DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline'),
          ),
        ],
      );
      await tester.pump();

      expect(find.text('最新の情報を取得できませんでした'), findsOneWidget);
      expect(find.textContaining('通信に失敗しました'), findsOneWidget);
      expect(find.textContaining('DCニッセイ外国株式インデックス'), findsWidgets);
      expect(find.text('再試行'), findsOneWidget);
      expect(find.text('エラーが発生しました'), findsNothing);
    });

    testWidgets('セッション確認中の画面でも前回のデータを見せる', (tester) async {
      await pump(tester, const SplashPage());
      expect(find.text('最新の情報を確認しています'), findsOneWidget);
      expect(find.textContaining('DCニッセイ外国株式インデックス'), findsWidgets);
    });
  });
}
