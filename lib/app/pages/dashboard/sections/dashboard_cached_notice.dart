import 'package:flutter/material.dart';
import 'package:nissay_401k/app/ui/components/app_surface_card.dart';
import 'package:nissay_401k/app/ui/nissay_formatters.dart';
import 'package:nissay_401k/app/ui/theme/app_palette.dart';

/// 表示中のデータが前回取得したものであることを伝える。
class DashboardCachedNotice extends StatelessWidget {
  const DashboardCachedNotice({
    required this.date,
    this.errorMessage,
    this.onRetry,
    super.key,
  });

  /// 表示中のデータの照会日時。
  final DateTime date;

  /// 更新に失敗した場合の文言。null なら更新中。
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failed = errorMessage != null;
    final color = failed ? AppPalette.coral : AppPalette.teal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: AppSurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (failed)
              Icon(Icons.cloud_off_rounded, color: color)
            else
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2.4),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    failed ? '最新の情報を取得できませんでした' : '最新の情報を確認しています',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppPalette.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      ?errorMessage,
                      '${DashboardFormatter().toDateTime(date)} 時点の内容を表示しています。',
                    ].join('\n'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppPalette.ink.withValues(alpha: 0.72),
                      height: 1.5,
                    ),
                  ),
                  if (onRetry case final onRetry?) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('再試行'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
