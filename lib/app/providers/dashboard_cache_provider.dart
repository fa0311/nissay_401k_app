import 'dart:convert';

import 'package:nissay_401k/app/models/nissay_dashboard_model.dart';
import 'package:nissay_401k/app/providers/secure_storage_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_cache_provider.g.dart';

const _storageKey = 'dashboard_cache_v1';

/// 最後に取得できたダッシュボード。
///
/// 起動直後や通信できないときに前回の内容を表示するために使う。
/// 資産額を含むため、ログイン情報と同じく暗号化して端末内に保存する。
@Riverpod(keepAlive: true)
class DashboardCache extends _$DashboardCache {
  @override
  Future<NissayDashboard?> build() async {
    final storage = ref.watch(secureStorageProvider);
    final raw = await storage.read(key: _storageKey);
    if (raw == null) {
      return null;
    }
    try {
      return NissayDashboard.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // 壊れている・古い形式のキャッシュは捨てる。
      await storage.delete(key: _storageKey);
      return null;
    }
  }

  Future<void> save(NissayDashboard dashboard) async {
    await ref.read(secureStorageProvider).write(key: _storageKey, value: jsonEncode(dashboard.toJson()));
    state = AsyncData(dashboard);
  }

  Future<void> clear() async {
    await ref.read(secureStorageProvider).delete(key: _storageKey);
    state = const AsyncData(null);
  }
}
