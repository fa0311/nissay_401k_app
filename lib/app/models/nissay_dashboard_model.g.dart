// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nissay_dashboard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NissayDashboard _$NissayDashboardFromJson(Map<String, dynamic> json) =>
    _NissayDashboard(
      userName: json['userName'] as String,
      planName: json['planName'] as String,
      lastLogin: DateTime.parse(json['lastLogin'] as String),
      totalAsset: (json['totalAsset'] as num).toInt(),
      totalContribution: (json['totalContribution'] as num).toInt(),
      totalProfitLoss: (json['totalProfitLoss'] as num).toInt(),
      roi: (json['roi'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      contributionAmount: (json['contributionAmount'] as num).toInt(),
      contributionDate: DateTime.parse(json['contributionDate'] as String),
      holdings: (json['holdings'] as List<dynamic>)
          .map(
            (e) => NissayDashboardHolding.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      historyEntries: (json['historyEntries'] as List<dynamic>)
          .map(
            (e) =>
                NissayDashboardHistoryEntry.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$NissayDashboardToJson(_NissayDashboard instance) =>
    <String, dynamic>{
      'userName': instance.userName,
      'planName': instance.planName,
      'lastLogin': instance.lastLogin.toIso8601String(),
      'totalAsset': instance.totalAsset,
      'totalContribution': instance.totalContribution,
      'totalProfitLoss': instance.totalProfitLoss,
      'roi': instance.roi,
      'date': instance.date.toIso8601String(),
      'contributionAmount': instance.contributionAmount,
      'contributionDate': instance.contributionDate.toIso8601String(),
      'holdings': instance.holdings,
      'historyEntries': instance.historyEntries,
    };

_NissayDashboardHolding _$NissayDashboardHoldingFromJson(
  Map<String, dynamic> json,
) => _NissayDashboardHolding(
  operationType: json['operationType'] as String,
  productName: json['productName'] as String,
  totalAsset: (json['totalAsset'] as num).toInt(),
  profitLoss: (json['profitLoss'] as num).toInt(),
  assetRatio: (json['assetRatio'] as num).toDouble(),
  nextContributionRatio: (json['nextContributionRatio'] as num?)?.toDouble(),
);

Map<String, dynamic> _$NissayDashboardHoldingToJson(
  _NissayDashboardHolding instance,
) => <String, dynamic>{
  'operationType': instance.operationType,
  'productName': instance.productName,
  'totalAsset': instance.totalAsset,
  'profitLoss': instance.profitLoss,
  'assetRatio': instance.assetRatio,
  'nextContributionRatio': instance.nextContributionRatio,
};

_NissayDashboardHistoryEntry _$NissayDashboardHistoryEntryFromJson(
  Map<String, dynamic> json,
) => _NissayDashboardHistoryEntry(
  date: DateTime.parse(json['date'] as String),
  totalAsset: (json['totalAsset'] as num).toInt(),
  totalContribution: (json['totalContribution'] as num).toInt(),
  totalProfitLoss: (json['totalProfitLoss'] as num).toInt(),
);

Map<String, dynamic> _$NissayDashboardHistoryEntryToJson(
  _NissayDashboardHistoryEntry instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'totalAsset': instance.totalAsset,
  'totalContribution': instance.totalContribution,
  'totalProfitLoss': instance.totalProfitLoss,
};
