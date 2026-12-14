// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_cache_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 最後に取得できたダッシュボード。
///
/// 起動直後や通信できないときに前回の内容を表示するために使う。
/// 資産額を含むため、ログイン情報と同じく暗号化して端末内に保存する。

@ProviderFor(DashboardCache)
final dashboardCacheProvider = DashboardCacheProvider._();

/// 最後に取得できたダッシュボード。
///
/// 起動直後や通信できないときに前回の内容を表示するために使う。
/// 資産額を含むため、ログイン情報と同じく暗号化して端末内に保存する。
final class DashboardCacheProvider
    extends $AsyncNotifierProvider<DashboardCache, NissayDashboard?> {
  /// 最後に取得できたダッシュボード。
  ///
  /// 起動直後や通信できないときに前回の内容を表示するために使う。
  /// 資産額を含むため、ログイン情報と同じく暗号化して端末内に保存する。
  DashboardCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardCacheHash();

  @$internal
  @override
  DashboardCache create() => DashboardCache();
}

String _$dashboardCacheHash() => r'7bb0698f82e76649ba57264a1dd0918ee6682a5f';

/// 最後に取得できたダッシュボード。
///
/// 起動直後や通信できないときに前回の内容を表示するために使う。
/// 資産額を含むため、ログイン情報と同じく暗号化して端末内に保存する。

abstract class _$DashboardCache extends $AsyncNotifier<NissayDashboard?> {
  FutureOr<NissayDashboard?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NissayDashboard?>, NissayDashboard?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NissayDashboard?>, NissayDashboard?>,
              AsyncValue<NissayDashboard?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
