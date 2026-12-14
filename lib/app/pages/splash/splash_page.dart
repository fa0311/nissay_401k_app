import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:nissay_401k/app/pages/dashboard/dashboard_content.dart';
import 'package:nissay_401k/app/pages/dashboard/sections/dashboard_cached_notice.dart';
import 'package:nissay_401k/app/providers/dashboard_cache_provider.dart';
import 'package:nissay_401k/app/ui/components/app_logo.dart';
import 'package:nissay_401k/app/ui/layout/app_page_scaffold.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // セッション確認を待つ間も、前回のデータがあれば先に見せる。
    if (ref.watch(dashboardCacheProvider).value case final cached?) {
      return AppPageScaffold(
        appBar: const AppPageAppBar(title: 'Dashboard'),
        body: Column(
          children: [
            DashboardCachedNotice(date: cached.date),
            DashboardLoadedView(data: cached),
          ],
        ),
      );
    }

    return const AppPageScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppLogo(),
          AppPageLoading(
            title: 'Nissay 401kへようこそ',
            message: 'データを読み込んでいます。',
          ),
        ],
      ),
    );
  }
}
