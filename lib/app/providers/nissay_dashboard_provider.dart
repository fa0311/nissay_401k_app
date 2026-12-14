import 'dart:async' as async;

import 'package:collection/collection.dart';
import 'package:nissay_401k/app/models/nissay_dashboard_model.dart';
import 'package:nissay_401k/app/providers/dashboard_cache_provider.dart';
import 'package:nissay_401k/app/providers/logger.dart';
import 'package:nissay_401k/app/providers/nissay_client_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'nissay_dashboard_provider.g.dart';

@riverpod
Future<NissayDashboard> nissayDashboard(Ref ref) async {
  final repository = await ref.watch(nissayRepositoryProvider.future);

  final (header, currentAssets, contribution, historicalAssets) = await _unwrapFirstError(
    (
      repository.fetchHeader(),
      repository.fetchCurrentAssets(),
      repository.fetchContribution(),
      repository.fetchHistoricalAssets(),
    ).wait,
  );

  final dashboard = NissayDashboard(
    userName: header.name,
    planName: currentAssets.planName,
    lastLogin: currentAssets.lastLogin,
    totalAsset: currentAssets.totalAsset,
    totalContribution: currentAssets.totalContribution,
    totalProfitLoss: currentAssets.totalProfitLoss,
    roi: currentAssets.roi,
    date: currentAssets.date,
    contributionAmount: contribution.contributionAmount,
    contributionDate: contribution.contributionDate,
    holdings: [
      for (final holding in currentAssets.holdings)
        NissayDashboardHolding(
          operationType: holding.operationType,
          productName: holding.productName,
          totalAsset: holding.totalAsset,
          profitLoss: holding.profitLoss,
          assetRatio: holding.assetRatio,
          nextContributionRatio: contribution.allocations.firstWhereOrNull((allocation) {
            return allocation.operationType == holding.operationType && allocation.productName == holding.productName;
          })?.contributionRatio,
        ),
    ],
    historyEntries: [
      for (final entry in historicalAssets.entries)
        NissayDashboardHistoryEntry(
          date: entry.date,
          totalAsset: entry.totalAsset,
          totalContribution: entry.totalContribution,
          totalProfitLoss: entry.totalProfitLoss,
        ),
    ],
  );

  // 次回の起動時や通信できないときに表示できるよう保存しておく。
  if (ref.mounted) {
    try {
      await ref.read(dashboardCacheProvider.notifier).save(dashboard);
    } on Exception catch (error, stackTrace) {
      // 保存できなくても、取得できたデータの表示は続ける。
      ref.read(loggerProvider).error('Failed to cache dashboard', error, stackTrace);
    }
  }
  return dashboard;
}

typedef _RecordErrors = (async.AsyncError?, async.AsyncError?, async.AsyncError?, async.AsyncError?);

/// 並列取得のどれかが失敗したとき、最初の例外をそのまま投げ直す。
///
/// [ParallelWaitError] のままだと、原因 (通信エラーかサイトの仕様変更か) を画面で伝えられない。
Future<T> _unwrapFirstError<T>(Future<T> future) async {
  try {
    return await future;
    // record の `.wait` は失敗を Error として投げるため、ここでだけ Error を捕まえる。
    // ignore: avoid_catching_errors
  } on ParallelWaitError<Object?, _RecordErrors> catch (parallelError) {
    final (a, b, c, d) = parallelError.errors;
    final first = a ?? b ?? c ?? d;
    if (first == null) {
      rethrow;
    }
    Error.throwWithStackTrace(first.error, first.stackTrace);
  }
}
