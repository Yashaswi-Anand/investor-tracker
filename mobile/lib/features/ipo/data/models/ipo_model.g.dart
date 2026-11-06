// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ipo_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_IpoModel _$IpoModelFromJson(Map<String, dynamic> json) => _IpoModel(
  slug: json['slug'] as String,
  name: json['name'] as String,
  shortName: json['short_name'] as String?,
  board: json['board'] as String?,
  status: json['status'] as String?,
  symbol: json['symbol'] as String?,
  priceBandLow: readDouble(json['price_band_low']),
  priceBandHigh: readDouble(json['price_band_high']),
  lotSize: readInt(json['lot_size']),
  minInvestment: readDouble(json['min_investment']),
  issueSize: json['issue_size'] as String?,
  issueSizeShares: readInt(json['issue_size_shares']),
  faceValue: readDouble(json['face_value']),
  gmp: readDouble(json['gmp']),
  gmpUpdatedAt: json['gmp_updated_at'] as String?,
  openDate: json['open_date'] as String?,
  closeDate: json['close_date'] as String?,
  allotmentDate: json['allotment_date'] as String?,
  refundDate: json['refund_date'] as String?,
  dematDate: json['demat_date'] as String?,
  listingDate: json['listing_date'] as String?,
  registrar: json['registrar'] as String?,
  registrarUrl: json['registrar_url'] as String?,
  leadManagers: json['lead_managers'] == null
      ? const <String>[]
      : readStringList(json['lead_managers']),
  subscriptionQib: readDouble(json['subscription_qib']),
  subscriptionNii: readDouble(json['subscription_nii']),
  subscriptionRetail: readDouble(json['subscription_retail']),
  subscriptionEmp: readDouble(json['subscription_emp']),
  subscriptionTotal: readDouble(json['subscription_total']),
  listingPrice: readDouble(json['listing_price']),
  listingGainPct: readDouble(json['listing_gain_pct']),
  locked: json['locked'] == null
      ? const <String>[]
      : readStringList(json['locked']),
  updatedAt: json['updated_at'] as String?,
  details: json['details'] == null
      ? const <String, dynamic>{}
      : readJsonObject(json['details']),
  manual: json['manual'] == null
      ? const <String, dynamic>{}
      : readJsonObject(json['manual']),
);

Map<String, dynamic> _$IpoModelToJson(_IpoModel instance) => <String, dynamic>{
  'slug': instance.slug,
  'name': instance.name,
  'short_name': instance.shortName,
  'board': instance.board,
  'status': instance.status,
  'symbol': instance.symbol,
  'price_band_low': instance.priceBandLow,
  'price_band_high': instance.priceBandHigh,
  'lot_size': instance.lotSize,
  'min_investment': instance.minInvestment,
  'issue_size': instance.issueSize,
  'issue_size_shares': instance.issueSizeShares,
  'face_value': instance.faceValue,
  'gmp': instance.gmp,
  'gmp_updated_at': instance.gmpUpdatedAt,
  'open_date': instance.openDate,
  'close_date': instance.closeDate,
  'allotment_date': instance.allotmentDate,
  'refund_date': instance.refundDate,
  'demat_date': instance.dematDate,
  'listing_date': instance.listingDate,
  'registrar': instance.registrar,
  'registrar_url': instance.registrarUrl,
  'lead_managers': instance.leadManagers,
  'subscription_qib': instance.subscriptionQib,
  'subscription_nii': instance.subscriptionNii,
  'subscription_retail': instance.subscriptionRetail,
  'subscription_emp': instance.subscriptionEmp,
  'subscription_total': instance.subscriptionTotal,
  'listing_price': instance.listingPrice,
  'listing_gain_pct': instance.listingGainPct,
  'locked': instance.locked,
  'updated_at': instance.updatedAt,
  'details': instance.details,
  'manual': instance.manual,
};

_GmpRowModel _$GmpRowModelFromJson(Map<String, dynamic> json) => _GmpRowModel(
  recordedAt: json['recorded_at'] as String,
  gmp: readDouble(json['gmp']),
  slug: json['slug'] as String?,
);

Map<String, dynamic> _$GmpRowModelToJson(_GmpRowModel instance) =>
    <String, dynamic>{
      'recorded_at': instance.recordedAt,
      'gmp': instance.gmp,
      'slug': instance.slug,
    };

_SubscriptionRowModel _$SubscriptionRowModelFromJson(
  Map<String, dynamic> json,
) => _SubscriptionRowModel(
  recordedAt: json['recorded_at'] as String,
  qib: readDouble(json['qib']),
  nii: readDouble(json['nii']),
  retail: readDouble(json['retail']),
  total: readDouble(json['total']),
);

Map<String, dynamic> _$SubscriptionRowModelToJson(
  _SubscriptionRowModel instance,
) => <String, dynamic>{
  'recorded_at': instance.recordedAt,
  'qib': instance.qib,
  'nii': instance.nii,
  'retail': instance.retail,
  'total': instance.total,
};
