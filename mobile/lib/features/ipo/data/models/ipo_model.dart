import 'package:freezed_annotation/freezed_annotation.dart';

part 'ipo_model.freezed.dart';
part 'ipo_model.g.dart';

/// Postgres `numeric` arrives as a JSON number from PostgREST, but a value
/// typed by hand in the dashboard can arrive as a string. Both are read;
/// anything else is null rather than a crash.
double? readDouble(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text.replaceAll(',', '').trim()),
  _ => null,
};

int? readInt(Object? value) => switch (value) {
  final int number => number,
  final num number => number.round(),
  final String text => int.tryParse(text.replaceAll(',', '').trim()),
  _ => null,
};

List<String> readStringList(Object? value) => value is List<Object?>
    ? [
        for (final item in value)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ]
    : const [];

Map<String, dynamic> readJsonObject(Object? value) =>
    value is Map<String, dynamic> ? value : const {};

/// One row of the `ipos` table (database/schema.sql).
@freezed
abstract class IpoModel with _$IpoModel {
  const factory IpoModel({
    required String slug,
    required String name,
    String? shortName,
    String? board,
    String? status,
    String? symbol,
    @JsonKey(fromJson: readDouble) double? priceBandLow,
    @JsonKey(fromJson: readDouble) double? priceBandHigh,
    @JsonKey(fromJson: readInt) int? lotSize,
    @JsonKey(fromJson: readDouble) double? minInvestment,
    String? issueSize,
    @JsonKey(fromJson: readInt) int? issueSizeShares,
    @JsonKey(fromJson: readDouble) double? faceValue,
    @JsonKey(fromJson: readDouble) double? gmp,
    String? gmpUpdatedAt,
    String? openDate,
    String? closeDate,
    String? allotmentDate,
    String? refundDate,
    String? dematDate,
    String? listingDate,
    String? registrar,
    String? registrarUrl,
    @JsonKey(fromJson: readStringList)
    @Default(<String>[])
    List<String> leadManagers,
    @JsonKey(fromJson: readDouble) double? subscriptionQib,
    @JsonKey(fromJson: readDouble) double? subscriptionNii,
    @JsonKey(fromJson: readDouble) double? subscriptionRetail,
    @JsonKey(fromJson: readDouble) double? subscriptionEmp,
    @JsonKey(fromJson: readDouble) double? subscriptionTotal,
    @JsonKey(fromJson: readDouble) double? listingPrice,
    @JsonKey(fromJson: readDouble) double? listingGainPct,
    @JsonKey(fromJson: readStringList) @Default(<String>[]) List<String> locked,
    String? updatedAt,
    @JsonKey(fromJson: readJsonObject)
    @Default(<String, dynamic>{})
    Map<String, dynamic> details,
    @JsonKey(fromJson: readJsonObject)
    @Default(<String, dynamic>{})
    Map<String, dynamic> manual,
  }) = _IpoModel;

  factory IpoModel.fromJson(Map<String, dynamic> json) =>
      _$IpoModelFromJson(json);
}

/// One row of `gmp_history` or of the cross-IPO snapshot query.
@freezed
abstract class GmpRowModel with _$GmpRowModel {
  const factory GmpRowModel({
    required String recordedAt,
    @JsonKey(fromJson: readDouble) double? gmp,
    String? slug,
  }) = _GmpRowModel;

  factory GmpRowModel.fromJson(Map<String, dynamic> json) =>
      _$GmpRowModelFromJson(json);
}

/// One row of `subscription_history`.
@freezed
abstract class SubscriptionRowModel with _$SubscriptionRowModel {
  const factory SubscriptionRowModel({
    required String recordedAt,
    @JsonKey(fromJson: readDouble) double? qib,
    @JsonKey(fromJson: readDouble) double? nii,
    @JsonKey(fromJson: readDouble) double? retail,
    @JsonKey(fromJson: readDouble) double? total,
  }) = _SubscriptionRowModel;

  factory SubscriptionRowModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionRowModelFromJson(json);
}
