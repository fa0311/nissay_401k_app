import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:nissay_401k/app/pages/dashboard/dashboard_content.dart';
import 'package:nissay_401k/app/pages/dashboard/sections/dashboard_cached_notice.dart';
import 'package:nissay_401k/app/providers/dashboard_cache_provider.dart';
import 'package:nissay_401k/app/providers/nissay_dashboard_provider.dart';
import 'package:nissay_401k/app/providers/nissay_session_provider.dart';
import 'package:nissay_401k/app/ui/components/app_release_notice.dart';
import 'package:nissay_401k/app/ui/layout/app_page_scaffold.dart';
import 'package:nissay_401k/app/utils/error_message.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(nissayDashboardProvider);
    final cached = ref.watch(dashboardCacheProvider).value;

    Future<void> reload() async {
      await ref.read(nissaySessionCheckProvider.notifier).orRefresh();
      final _ = await ref.refresh(nissayDashboardProvider.future);
    }

    // 取得中・取得失敗でも、前回のデータがあればそれを表示し続ける。
    if (dashboard case AsyncLoading() || AsyncError() when cached != null) {
      return AppPageScaffold(
        appBar: const AppPageAppBar(title: 'Dashboard'),
        body: Column(
          children: [
            const AppReleaseNotice(),
            DashboardCachedNotice(
              date: cached.date,
              errorMessage: switch (dashboard) {
                AsyncError(:final error) => describeError(error),
                _ => null,
              },
              onRetry: dashboard is AsyncError ? reload : null,
            ),
            DashboardLoadedView(data: cached),
          ],
        ),
      );
    }

    return switch (dashboard) {
      AsyncData(:final value) => RefreshIndicator(
        onRefresh: reload,
        child: AppPageScaffold(
          appBar: const AppPageAppBar(
            title: 'Dashboard',
          ),
          body: Column(
            children: [
              const AppReleaseNotice(),
              DashboardLoadedView(
                data: value,
              ),
            ],
          ),
        ),
      ),
      AsyncError(:final error, :final stackTrace) => AppPageScaffold(
        appBar: const AppPageAppBar(title: 'Dashboard'),
        body: AppPageError(
          error: error,
          stackTrace: stackTrace,
        ),
      ),
      AsyncLoading() => const AppPageScaffold(
        appBar: AppPageAppBar(title: 'Dashboard'),
        body: AppPageLoading(
          title: 'ダッシュボードを読み込んでいます',
          message: '資産情報を取得しています。',
        ),
      ),
    };
  }
}
