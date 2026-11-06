// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ipo_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IpoModel {

 String get slug; String get name; String? get shortName; String? get board; String? get status; String? get symbol;@JsonKey(fromJson: readDouble) double? get priceBandLow;@JsonKey(fromJson: readDouble) double? get priceBandHigh;@JsonKey(fromJson: readInt) int? get lotSize;@JsonKey(fromJson: readDouble) double? get minInvestment; String? get issueSize;@JsonKey(fromJson: readInt) int? get issueSizeShares;@JsonKey(fromJson: readDouble) double? get faceValue;@JsonKey(fromJson: readDouble) double? get gmp; String? get gmpUpdatedAt; String? get openDate; String? get closeDate; String? get allotmentDate; String? get refundDate; String? get dematDate; String? get listingDate; String? get registrar; String? get registrarUrl;@JsonKey(fromJson: readStringList) List<String> get leadManagers;@JsonKey(fromJson: readDouble) double? get subscriptionQib;@JsonKey(fromJson: readDouble) double? get subscriptionNii;@JsonKey(fromJson: readDouble) double? get subscriptionRetail;@JsonKey(fromJson: readDouble) double? get subscriptionEmp;@JsonKey(fromJson: readDouble) double? get subscriptionTotal;@JsonKey(fromJson: readDouble) double? get listingPrice;@JsonKey(fromJson: readDouble) double? get listingGainPct;@JsonKey(fromJson: readStringList) List<String> get locked; String? get updatedAt;@JsonKey(fromJson: readJsonObject) Map<String, dynamic> get details;@JsonKey(fromJson: readJsonObject) Map<String, dynamic> get manual;
/// Create a copy of IpoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IpoModelCopyWith<IpoModel> get copyWith => _$IpoModelCopyWithImpl<IpoModel>(this as IpoModel, _$identity);

  /// Serializes this IpoModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IpoModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.board, board) || other.board == board)&&(identical(other.status, status) || other.status == status)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.priceBandLow, priceBandLow) || other.priceBandLow == priceBandLow)&&(identical(other.priceBandHigh, priceBandHigh) || other.priceBandHigh == priceBandHigh)&&(identical(other.lotSize, lotSize) || other.lotSize == lotSize)&&(identical(other.minInvestment, minInvestment) || other.minInvestment == minInvestment)&&(identical(other.issueSize, issueSize) || other.issueSize == issueSize)&&(identical(other.issueSizeShares, issueSizeShares) || other.issueSizeShares == issueSizeShares)&&(identical(other.faceValue, faceValue) || other.faceValue == faceValue)&&(identical(other.gmp, gmp) || other.gmp == gmp)&&(identical(other.gmpUpdatedAt, gmpUpdatedAt) || other.gmpUpdatedAt == gmpUpdatedAt)&&(identical(other.openDate, openDate) || other.openDate == openDate)&&(identical(other.closeDate, closeDate) || other.closeDate == closeDate)&&(identical(other.allotmentDate, allotmentDate) || other.allotmentDate == allotmentDate)&&(identical(other.refundDate, refundDate) || other.refundDate == refundDate)&&(identical(other.dematDate, dematDate) || other.dematDate == dematDate)&&(identical(other.listingDate, listingDate) || other.listingDate == listingDate)&&(identical(other.registrar, registrar) || other.registrar == registrar)&&(identical(other.registrarUrl, registrarUrl) || other.registrarUrl == registrarUrl)&&const DeepCollectionEquality().equals(other.leadManagers, leadManagers)&&(identical(other.subscriptionQib, subscriptionQib) || other.subscriptionQib == subscriptionQib)&&(identical(other.subscriptionNii, subscriptionNii) || other.subscriptionNii == subscriptionNii)&&(identical(other.subscriptionRetail, subscriptionRetail) || other.subscriptionRetail == subscriptionRetail)&&(identical(other.subscriptionEmp, subscriptionEmp) || other.subscriptionEmp == subscriptionEmp)&&(identical(other.subscriptionTotal, subscriptionTotal) || other.subscriptionTotal == subscriptionTotal)&&(identical(other.listingPrice, listingPrice) || other.listingPrice == listingPrice)&&(identical(other.listingGainPct, listingGainPct) || other.listingGainPct == listingGainPct)&&const DeepCollectionEquality().equals(other.locked, locked)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.details, details)&&const DeepCollectionEquality().equals(other.manual, manual));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,slug,name,shortName,board,status,symbol,priceBandLow,priceBandHigh,lotSize,minInvestment,issueSize,issueSizeShares,faceValue,gmp,gmpUpdatedAt,openDate,closeDate,allotmentDate,refundDate,dematDate,listingDate,registrar,registrarUrl,const DeepCollectionEquality().hash(leadManagers),subscriptionQib,subscriptionNii,subscriptionRetail,subscriptionEmp,subscriptionTotal,listingPrice,listingGainPct,const DeepCollectionEquality().hash(locked),updatedAt,const DeepCollectionEquality().hash(details),const DeepCollectionEquality().hash(manual)]);

@override
String toString() {
  return 'IpoModel(slug: $slug, name: $name, shortName: $shortName, board: $board, status: $status, symbol: $symbol, priceBandLow: $priceBandLow, priceBandHigh: $priceBandHigh, lotSize: $lotSize, minInvestment: $minInvestment, issueSize: $issueSize, issueSizeShares: $issueSizeShares, faceValue: $faceValue, gmp: $gmp, gmpUpdatedAt: $gmpUpdatedAt, openDate: $openDate, closeDate: $closeDate, allotmentDate: $allotmentDate, refundDate: $refundDate, dematDate: $dematDate, listingDate: $listingDate, registrar: $registrar, registrarUrl: $registrarUrl, leadManagers: $leadManagers, subscriptionQib: $subscriptionQib, subscriptionNii: $subscriptionNii, subscriptionRetail: $subscriptionRetail, subscriptionEmp: $subscriptionEmp, subscriptionTotal: $subscriptionTotal, listingPrice: $listingPrice, listingGainPct: $listingGainPct, locked: $locked, updatedAt: $updatedAt, details: $details, manual: $manual)';
}


}

/// @nodoc
abstract mixin class $IpoModelCopyWith<$Res>  {
  factory $IpoModelCopyWith(IpoModel value, $Res Function(IpoModel) _then) = _$IpoModelCopyWithImpl;
@useResult
$Res call({
 String slug, String name, String? shortName, String? board, String? status, String? symbol,@JsonKey(fromJson: readDouble) double? priceBandLow,@JsonKey(fromJson: readDouble) double? priceBandHigh,@JsonKey(fromJson: readInt) int? lotSize,@JsonKey(fromJson: readDouble) double? minInvestment, String? issueSize,@JsonKey(fromJson: readInt) int? issueSizeShares,@JsonKey(fromJson: readDouble) double? faceValue,@JsonKey(fromJson: readDouble) double? gmp, String? gmpUpdatedAt, String? openDate, String? closeDate, String? allotmentDate, String? refundDate, String? dematDate, String? listingDate, String? registrar, String? registrarUrl,@JsonKey(fromJson: readStringList) List<String> leadManagers,@JsonKey(fromJson: readDouble) double? subscriptionQib,@JsonKey(fromJson: readDouble) double? subscriptionNii,@JsonKey(fromJson: readDouble) double? subscriptionRetail,@JsonKey(fromJson: readDouble) double? subscriptionEmp,@JsonKey(fromJson: readDouble) double? subscriptionTotal,@JsonKey(fromJson: readDouble) double? listingPrice,@JsonKey(fromJson: readDouble) double? listingGainPct,@JsonKey(fromJson: readStringList) List<String> locked, String? updatedAt,@JsonKey(fromJson: readJsonObject) Map<String, dynamic> details,@JsonKey(fromJson: readJsonObject) Map<String, dynamic> manual
});




}
/// @nodoc
class _$IpoModelCopyWithImpl<$Res>
    implements $IpoModelCopyWith<$Res> {
  _$IpoModelCopyWithImpl(this._self, this._then);

  final IpoModel _self;
  final $Res Function(IpoModel) _then;

/// Create a copy of IpoModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,Object? shortName = freezed,Object? board = freezed,Object? status = freezed,Object? symbol = freezed,Object? priceBandLow = freezed,Object? priceBandHigh = freezed,Object? lotSize = freezed,Object? minInvestment = freezed,Object? issueSize = freezed,Object? issueSizeShares = freezed,Object? faceValue = freezed,Object? gmp = freezed,Object? gmpUpdatedAt = freezed,Object? openDate = freezed,Object? closeDate = freezed,Object? allotmentDate = freezed,Object? refundDate = freezed,Object? dematDate = freezed,Object? listingDate = freezed,Object? registrar = freezed,Object? registrarUrl = freezed,Object? leadManagers = null,Object? subscriptionQib = freezed,Object? subscriptionNii = freezed,Object? subscriptionRetail = freezed,Object? subscriptionEmp = freezed,Object? subscriptionTotal = freezed,Object? listingPrice = freezed,Object? listingGainPct = freezed,Object? locked = null,Object? updatedAt = freezed,Object? details = null,Object? manual = null,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,priceBandLow: freezed == priceBandLow ? _self.priceBandLow : priceBandLow // ignore: cast_nullable_to_non_nullable
as double?,priceBandHigh: freezed == priceBandHigh ? _self.priceBandHigh : priceBandHigh // ignore: cast_nullable_to_non_nullable
as double?,lotSize: freezed == lotSize ? _self.lotSize : lotSize // ignore: cast_nullable_to_non_nullable
as int?,minInvestment: freezed == minInvestment ? _self.minInvestment : minInvestment // ignore: cast_nullable_to_non_nullable
as double?,issueSize: freezed == issueSize ? _self.issueSize : issueSize // ignore: cast_nullable_to_non_nullable
as String?,issueSizeShares: freezed == issueSizeShares ? _self.issueSizeShares : issueSizeShares // ignore: cast_nullable_to_non_nullable
as int?,faceValue: freezed == faceValue ? _self.faceValue : faceValue // ignore: cast_nullable_to_non_nullable
as double?,gmp: freezed == gmp ? _self.gmp : gmp // ignore: cast_nullable_to_non_nullable
as double?,gmpUpdatedAt: freezed == gmpUpdatedAt ? _self.gmpUpdatedAt : gmpUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,openDate: freezed == openDate ? _self.openDate : openDate // ignore: cast_nullable_to_non_nullable
as String?,closeDate: freezed == closeDate ? _self.closeDate : closeDate // ignore: cast_nullable_to_non_nullable
as String?,allotmentDate: freezed == allotmentDate ? _self.allotmentDate : allotmentDate // ignore: cast_nullable_to_non_nullable
as String?,refundDate: freezed == refundDate ? _self.refundDate : refundDate // ignore: cast_nullable_to_non_nullable
as String?,dematDate: freezed == dematDate ? _self.dematDate : dematDate // ignore: cast_nullable_to_non_nullable
as String?,listingDate: freezed == listingDate ? _self.listingDate : listingDate // ignore: cast_nullable_to_non_nullable
as String?,registrar: freezed == registrar ? _self.registrar : registrar // ignore: cast_nullable_to_non_nullable
as String?,registrarUrl: freezed == registrarUrl ? _self.registrarUrl : registrarUrl // ignore: cast_nullable_to_non_nullable
as String?,leadManagers: null == leadManagers ? _self.leadManagers : leadManagers // ignore: cast_nullable_to_non_nullable
as List<String>,subscriptionQib: freezed == subscriptionQib ? _self.subscriptionQib : subscriptionQib // ignore: cast_nullable_to_non_nullable
as double?,subscriptionNii: freezed == subscriptionNii ? _self.subscriptionNii : subscriptionNii // ignore: cast_nullable_to_non_nullable
as double?,subscriptionRetail: freezed == subscriptionRetail ? _self.subscriptionRetail : subscriptionRetail // ignore: cast_nullable_to_non_nullable
as double?,subscriptionEmp: freezed == subscriptionEmp ? _self.subscriptionEmp : subscriptionEmp // ignore: cast_nullable_to_non_nullable
as double?,subscriptionTotal: freezed == subscriptionTotal ? _self.subscriptionTotal : subscriptionTotal // ignore: cast_nullable_to_non_nullable
as double?,listingPrice: freezed == listingPrice ? _self.listingPrice : listingPrice // ignore: cast_nullable_to_non_nullable
as double?,listingGainPct: freezed == listingGainPct ? _self.listingGainPct : listingGainPct // ignore: cast_nullable_to_non_nullable
as double?,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,manual: null == manual ? _self.manual : manual // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [IpoModel].
extension IpoModelPatterns on IpoModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IpoModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IpoModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IpoModel value)  $default,){
final _that = this;
switch (_that) {
case _IpoModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IpoModel value)?  $default,){
final _that = this;
switch (_that) {
case _IpoModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String name,  String? shortName,  String? board,  String? status,  String? symbol, @JsonKey(fromJson: readDouble)  double? priceBandLow, @JsonKey(fromJson: readDouble)  double? priceBandHigh, @JsonKey(fromJson: readInt)  int? lotSize, @JsonKey(fromJson: readDouble)  double? minInvestment,  String? issueSize, @JsonKey(fromJson: readInt)  int? issueSizeShares, @JsonKey(fromJson: readDouble)  double? faceValue, @JsonKey(fromJson: readDouble)  double? gmp,  String? gmpUpdatedAt,  String? openDate,  String? closeDate,  String? allotmentDate,  String? refundDate,  String? dematDate,  String? listingDate,  String? registrar,  String? registrarUrl, @JsonKey(fromJson: readStringList)  List<String> leadManagers, @JsonKey(fromJson: readDouble)  double? subscriptionQib, @JsonKey(fromJson: readDouble)  double? subscriptionNii, @JsonKey(fromJson: readDouble)  double? subscriptionRetail, @JsonKey(fromJson: readDouble)  double? subscriptionEmp, @JsonKey(fromJson: readDouble)  double? subscriptionTotal, @JsonKey(fromJson: readDouble)  double? listingPrice, @JsonKey(fromJson: readDouble)  double? listingGainPct, @JsonKey(fromJson: readStringList)  List<String> locked,  String? updatedAt, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> details, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> manual)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IpoModel() when $default != null:
return $default(_that.slug,_that.name,_that.shortName,_that.board,_that.status,_that.symbol,_that.priceBandLow,_that.priceBandHigh,_that.lotSize,_that.minInvestment,_that.issueSize,_that.issueSizeShares,_that.faceValue,_that.gmp,_that.gmpUpdatedAt,_that.openDate,_that.closeDate,_that.allotmentDate,_that.refundDate,_that.dematDate,_that.listingDate,_that.registrar,_that.registrarUrl,_that.leadManagers,_that.subscriptionQib,_that.subscriptionNii,_that.subscriptionRetail,_that.subscriptionEmp,_that.subscriptionTotal,_that.listingPrice,_that.listingGainPct,_that.locked,_that.updatedAt,_that.details,_that.manual);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String name,  String? shortName,  String? board,  String? status,  String? symbol, @JsonKey(fromJson: readDouble)  double? priceBandLow, @JsonKey(fromJson: readDouble)  double? priceBandHigh, @JsonKey(fromJson: readInt)  int? lotSize, @JsonKey(fromJson: readDouble)  double? minInvestment,  String? issueSize, @JsonKey(fromJson: readInt)  int? issueSizeShares, @JsonKey(fromJson: readDouble)  double? faceValue, @JsonKey(fromJson: readDouble)  double? gmp,  String? gmpUpdatedAt,  String? openDate,  String? closeDate,  String? allotmentDate,  String? refundDate,  String? dematDate,  String? listingDate,  String? registrar,  String? registrarUrl, @JsonKey(fromJson: readStringList)  List<String> leadManagers, @JsonKey(fromJson: readDouble)  double? subscriptionQib, @JsonKey(fromJson: readDouble)  double? subscriptionNii, @JsonKey(fromJson: readDouble)  double? subscriptionRetail, @JsonKey(fromJson: readDouble)  double? subscriptionEmp, @JsonKey(fromJson: readDouble)  double? subscriptionTotal, @JsonKey(fromJson: readDouble)  double? listingPrice, @JsonKey(fromJson: readDouble)  double? listingGainPct, @JsonKey(fromJson: readStringList)  List<String> locked,  String? updatedAt, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> details, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> manual)  $default,) {final _that = this;
switch (_that) {
case _IpoModel():
return $default(_that.slug,_that.name,_that.shortName,_that.board,_that.status,_that.symbol,_that.priceBandLow,_that.priceBandHigh,_that.lotSize,_that.minInvestment,_that.issueSize,_that.issueSizeShares,_that.faceValue,_that.gmp,_that.gmpUpdatedAt,_that.openDate,_that.closeDate,_that.allotmentDate,_that.refundDate,_that.dematDate,_that.listingDate,_that.registrar,_that.registrarUrl,_that.leadManagers,_that.subscriptionQib,_that.subscriptionNii,_that.subscriptionRetail,_that.subscriptionEmp,_that.subscriptionTotal,_that.listingPrice,_that.listingGainPct,_that.locked,_that.updatedAt,_that.details,_that.manual);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String name,  String? shortName,  String? board,  String? status,  String? symbol, @JsonKey(fromJson: readDouble)  double? priceBandLow, @JsonKey(fromJson: readDouble)  double? priceBandHigh, @JsonKey(fromJson: readInt)  int? lotSize, @JsonKey(fromJson: readDouble)  double? minInvestment,  String? issueSize, @JsonKey(fromJson: readInt)  int? issueSizeShares, @JsonKey(fromJson: readDouble)  double? faceValue, @JsonKey(fromJson: readDouble)  double? gmp,  String? gmpUpdatedAt,  String? openDate,  String? closeDate,  String? allotmentDate,  String? refundDate,  String? dematDate,  String? listingDate,  String? registrar,  String? registrarUrl, @JsonKey(fromJson: readStringList)  List<String> leadManagers, @JsonKey(fromJson: readDouble)  double? subscriptionQib, @JsonKey(fromJson: readDouble)  double? subscriptionNii, @JsonKey(fromJson: readDouble)  double? subscriptionRetail, @JsonKey(fromJson: readDouble)  double? subscriptionEmp, @JsonKey(fromJson: readDouble)  double? subscriptionTotal, @JsonKey(fromJson: readDouble)  double? listingPrice, @JsonKey(fromJson: readDouble)  double? listingGainPct, @JsonKey(fromJson: readStringList)  List<String> locked,  String? updatedAt, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> details, @JsonKey(fromJson: readJsonObject)  Map<String, dynamic> manual)?  $default,) {final _that = this;
switch (_that) {
case _IpoModel() when $default != null:
return $default(_that.slug,_that.name,_that.shortName,_that.board,_that.status,_that.symbol,_that.priceBandLow,_that.priceBandHigh,_that.lotSize,_that.minInvestment,_that.issueSize,_that.issueSizeShares,_that.faceValue,_that.gmp,_that.gmpUpdatedAt,_that.openDate,_that.closeDate,_that.allotmentDate,_that.refundDate,_that.dematDate,_that.listingDate,_that.registrar,_that.registrarUrl,_that.leadManagers,_that.subscriptionQib,_that.subscriptionNii,_that.subscriptionRetail,_that.subscriptionEmp,_that.subscriptionTotal,_that.listingPrice,_that.listingGainPct,_that.locked,_that.updatedAt,_that.details,_that.manual);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IpoModel implements IpoModel {
  const _IpoModel({required this.slug, required this.name, this.shortName, this.board, this.status, this.symbol, @JsonKey(fromJson: readDouble) this.priceBandLow, @JsonKey(fromJson: readDouble) this.priceBandHigh, @JsonKey(fromJson: readInt) this.lotSize, @JsonKey(fromJson: readDouble) this.minInvestment, this.issueSize, @JsonKey(fromJson: readInt) this.issueSizeShares, @JsonKey(fromJson: readDouble) this.faceValue, @JsonKey(fromJson: readDouble) this.gmp, this.gmpUpdatedAt, this.openDate, this.closeDate, this.allotmentDate, this.refundDate, this.dematDate, this.listingDate, this.registrar, this.registrarUrl, @JsonKey(fromJson: readStringList) final  List<String> leadManagers = const <String>[], @JsonKey(fromJson: readDouble) this.subscriptionQib, @JsonKey(fromJson: readDouble) this.subscriptionNii, @JsonKey(fromJson: readDouble) this.subscriptionRetail, @JsonKey(fromJson: readDouble) this.subscriptionEmp, @JsonKey(fromJson: readDouble) this.subscriptionTotal, @JsonKey(fromJson: readDouble) this.listingPrice, @JsonKey(fromJson: readDouble) this.listingGainPct, @JsonKey(fromJson: readStringList) final  List<String> locked = const <String>[], this.updatedAt, @JsonKey(fromJson: readJsonObject) final  Map<String, dynamic> details = const <String, dynamic>{}, @JsonKey(fromJson: readJsonObject) final  Map<String, dynamic> manual = const <String, dynamic>{}}): _leadManagers = leadManagers,_locked = locked,_details = details,_manual = manual;
  factory _IpoModel.fromJson(Map<String, dynamic> json) => _$IpoModelFromJson(json);

@override final  String slug;
@override final  String name;
@override final  String? shortName;
@override final  String? board;
@override final  String? status;
@override final  String? symbol;
@override@JsonKey(fromJson: readDouble) final  double? priceBandLow;
@override@JsonKey(fromJson: readDouble) final  double? priceBandHigh;
@override@JsonKey(fromJson: readInt) final  int? lotSize;
@override@JsonKey(fromJson: readDouble) final  double? minInvestment;
@override final  String? issueSize;
@override@JsonKey(fromJson: readInt) final  int? issueSizeShares;
@override@JsonKey(fromJson: readDouble) final  double? faceValue;
@override@JsonKey(fromJson: readDouble) final  double? gmp;
@override final  String? gmpUpdatedAt;
@override final  String? openDate;
@override final  String? closeDate;
@override final  String? allotmentDate;
@override final  String? refundDate;
@override final  String? dematDate;
@override final  String? listingDate;
@override final  String? registrar;
@override final  String? registrarUrl;
 final  List<String> _leadManagers;
@override@JsonKey(fromJson: readStringList) List<String> get leadManagers {
  if (_leadManagers is EqualUnmodifiableListView) return _leadManagers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_leadManagers);
}

@override@JsonKey(fromJson: readDouble) final  double? subscriptionQib;
@override@JsonKey(fromJson: readDouble) final  double? subscriptionNii;
@override@JsonKey(fromJson: readDouble) final  double? subscriptionRetail;
@override@JsonKey(fromJson: readDouble) final  double? subscriptionEmp;
@override@JsonKey(fromJson: readDouble) final  double? subscriptionTotal;
@override@JsonKey(fromJson: readDouble) final  double? listingPrice;
@override@JsonKey(fromJson: readDouble) final  double? listingGainPct;
 final  List<String> _locked;
@override@JsonKey(fromJson: readStringList) List<String> get locked {
  if (_locked is EqualUnmodifiableListView) return _locked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_locked);
}

@override final  String? updatedAt;
 final  Map<String, dynamic> _details;
@override@JsonKey(fromJson: readJsonObject) Map<String, dynamic> get details {
  if (_details is EqualUnmodifiableMapView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_details);
}

 final  Map<String, dynamic> _manual;
@override@JsonKey(fromJson: readJsonObject) Map<String, dynamic> get manual {
  if (_manual is EqualUnmodifiableMapView) return _manual;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_manual);
}


/// Create a copy of IpoModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IpoModelCopyWith<_IpoModel> get copyWith => __$IpoModelCopyWithImpl<_IpoModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IpoModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IpoModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.board, board) || other.board == board)&&(identical(other.status, status) || other.status == status)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.priceBandLow, priceBandLow) || other.priceBandLow == priceBandLow)&&(identical(other.priceBandHigh, priceBandHigh) || other.priceBandHigh == priceBandHigh)&&(identical(other.lotSize, lotSize) || other.lotSize == lotSize)&&(identical(other.minInvestment, minInvestment) || other.minInvestment == minInvestment)&&(identical(other.issueSize, issueSize) || other.issueSize == issueSize)&&(identical(other.issueSizeShares, issueSizeShares) || other.issueSizeShares == issueSizeShares)&&(identical(other.faceValue, faceValue) || other.faceValue == faceValue)&&(identical(other.gmp, gmp) || other.gmp == gmp)&&(identical(other.gmpUpdatedAt, gmpUpdatedAt) || other.gmpUpdatedAt == gmpUpdatedAt)&&(identical(other.openDate, openDate) || other.openDate == openDate)&&(identical(other.closeDate, closeDate) || other.closeDate == closeDate)&&(identical(other.allotmentDate, allotmentDate) || other.allotmentDate == allotmentDate)&&(identical(other.refundDate, refundDate) || other.refundDate == refundDate)&&(identical(other.dematDate, dematDate) || other.dematDate == dematDate)&&(identical(other.listingDate, listingDate) || other.listingDate == listingDate)&&(identical(other.registrar, registrar) || other.registrar == registrar)&&(identical(other.registrarUrl, registrarUrl) || other.registrarUrl == registrarUrl)&&const DeepCollectionEquality().equals(other._leadManagers, _leadManagers)&&(identical(other.subscriptionQib, subscriptionQib) || other.subscriptionQib == subscriptionQib)&&(identical(other.subscriptionNii, subscriptionNii) || other.subscriptionNii == subscriptionNii)&&(identical(other.subscriptionRetail, subscriptionRetail) || other.subscriptionRetail == subscriptionRetail)&&(identical(other.subscriptionEmp, subscriptionEmp) || other.subscriptionEmp == subscriptionEmp)&&(identical(other.subscriptionTotal, subscriptionTotal) || other.subscriptionTotal == subscriptionTotal)&&(identical(other.listingPrice, listingPrice) || other.listingPrice == listingPrice)&&(identical(other.listingGainPct, listingGainPct) || other.listingGainPct == listingGainPct)&&const DeepCollectionEquality().equals(other._locked, _locked)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._details, _details)&&const DeepCollectionEquality().equals(other._manual, _manual));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,slug,name,shortName,board,status,symbol,priceBandLow,priceBandHigh,lotSize,minInvestment,issueSize,issueSizeShares,faceValue,gmp,gmpUpdatedAt,openDate,closeDate,allotmentDate,refundDate,dematDate,listingDate,registrar,registrarUrl,const DeepCollectionEquality().hash(_leadManagers),subscriptionQib,subscriptionNii,subscriptionRetail,subscriptionEmp,subscriptionTotal,listingPrice,listingGainPct,const DeepCollectionEquality().hash(_locked),updatedAt,const DeepCollectionEquality().hash(_details),const DeepCollectionEquality().hash(_manual)]);

@override
String toString() {
  return 'IpoModel(slug: $slug, name: $name, shortName: $shortName, board: $board, status: $status, symbol: $symbol, priceBandLow: $priceBandLow, priceBandHigh: $priceBandHigh, lotSize: $lotSize, minInvestment: $minInvestment, issueSize: $issueSize, issueSizeShares: $issueSizeShares, faceValue: $faceValue, gmp: $gmp, gmpUpdatedAt: $gmpUpdatedAt, openDate: $openDate, closeDate: $closeDate, allotmentDate: $allotmentDate, refundDate: $refundDate, dematDate: $dematDate, listingDate: $listingDate, registrar: $registrar, registrarUrl: $registrarUrl, leadManagers: $leadManagers, subscriptionQib: $subscriptionQib, subscriptionNii: $subscriptionNii, subscriptionRetail: $subscriptionRetail, subscriptionEmp: $subscriptionEmp, subscriptionTotal: $subscriptionTotal, listingPrice: $listingPrice, listingGainPct: $listingGainPct, locked: $locked, updatedAt: $updatedAt, details: $details, manual: $manual)';
}


}

/// @nodoc
abstract mixin class _$IpoModelCopyWith<$Res> implements $IpoModelCopyWith<$Res> {
  factory _$IpoModelCopyWith(_IpoModel value, $Res Function(_IpoModel) _then) = __$IpoModelCopyWithImpl;
@override @useResult
$Res call({
 String slug, String name, String? shortName, String? board, String? status, String? symbol,@JsonKey(fromJson: readDouble) double? priceBandLow,@JsonKey(fromJson: readDouble) double? priceBandHigh,@JsonKey(fromJson: readInt) int? lotSize,@JsonKey(fromJson: readDouble) double? minInvestment, String? issueSize,@JsonKey(fromJson: readInt) int? issueSizeShares,@JsonKey(fromJson: readDouble) double? faceValue,@JsonKey(fromJson: readDouble) double? gmp, String? gmpUpdatedAt, String? openDate, String? closeDate, String? allotmentDate, String? refundDate, String? dematDate, String? listingDate, String? registrar, String? registrarUrl,@JsonKey(fromJson: readStringList) List<String> leadManagers,@JsonKey(fromJson: readDouble) double? subscriptionQib,@JsonKey(fromJson: readDouble) double? subscriptionNii,@JsonKey(fromJson: readDouble) double? subscriptionRetail,@JsonKey(fromJson: readDouble) double? subscriptionEmp,@JsonKey(fromJson: readDouble) double? subscriptionTotal,@JsonKey(fromJson: readDouble) double? listingPrice,@JsonKey(fromJson: readDouble) double? listingGainPct,@JsonKey(fromJson: readStringList) List<String> locked, String? updatedAt,@JsonKey(fromJson: readJsonObject) Map<String, dynamic> details,@JsonKey(fromJson: readJsonObject) Map<String, dynamic> manual
});




}
/// @nodoc
class __$IpoModelCopyWithImpl<$Res>
    implements _$IpoModelCopyWith<$Res> {
  __$IpoModelCopyWithImpl(this._self, this._then);

  final _IpoModel _self;
  final $Res Function(_IpoModel) _then;

/// Create a copy of IpoModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,Object? shortName = freezed,Object? board = freezed,Object? status = freezed,Object? symbol = freezed,Object? priceBandLow = freezed,Object? priceBandHigh = freezed,Object? lotSize = freezed,Object? minInvestment = freezed,Object? issueSize = freezed,Object? issueSizeShares = freezed,Object? faceValue = freezed,Object? gmp = freezed,Object? gmpUpdatedAt = freezed,Object? openDate = freezed,Object? closeDate = freezed,Object? allotmentDate = freezed,Object? refundDate = freezed,Object? dematDate = freezed,Object? listingDate = freezed,Object? registrar = freezed,Object? registrarUrl = freezed,Object? leadManagers = null,Object? subscriptionQib = freezed,Object? subscriptionNii = freezed,Object? subscriptionRetail = freezed,Object? subscriptionEmp = freezed,Object? subscriptionTotal = freezed,Object? listingPrice = freezed,Object? listingGainPct = freezed,Object? locked = null,Object? updatedAt = freezed,Object? details = null,Object? manual = null,}) {
  return _then(_IpoModel(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,priceBandLow: freezed == priceBandLow ? _self.priceBandLow : priceBandLow // ignore: cast_nullable_to_non_nullable
as double?,priceBandHigh: freezed == priceBandHigh ? _self.priceBandHigh : priceBandHigh // ignore: cast_nullable_to_non_nullable
as double?,lotSize: freezed == lotSize ? _self.lotSize : lotSize // ignore: cast_nullable_to_non_nullable
as int?,minInvestment: freezed == minInvestment ? _self.minInvestment : minInvestment // ignore: cast_nullable_to_non_nullable
as double?,issueSize: freezed == issueSize ? _self.issueSize : issueSize // ignore: cast_nullable_to_non_nullable
as String?,issueSizeShares: freezed == issueSizeShares ? _self.issueSizeShares : issueSizeShares // ignore: cast_nullable_to_non_nullable
as int?,faceValue: freezed == faceValue ? _self.faceValue : faceValue // ignore: cast_nullable_to_non_nullable
as double?,gmp: freezed == gmp ? _self.gmp : gmp // ignore: cast_nullable_to_non_nullable
as double?,gmpUpdatedAt: freezed == gmpUpdatedAt ? _self.gmpUpdatedAt : gmpUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,openDate: freezed == openDate ? _self.openDate : openDate // ignore: cast_nullable_to_non_nullable
as String?,closeDate: freezed == closeDate ? _self.closeDate : closeDate // ignore: cast_nullable_to_non_nullable
as String?,allotmentDate: freezed == allotmentDate ? _self.allotmentDate : allotmentDate // ignore: cast_nullable_to_non_nullable
as String?,refundDate: freezed == refundDate ? _self.refundDate : refundDate // ignore: cast_nullable_to_non_nullable
as String?,dematDate: freezed == dematDate ? _self.dematDate : dematDate // ignore: cast_nullable_to_non_nullable
as String?,listingDate: freezed == listingDate ? _self.listingDate : listingDate // ignore: cast_nullable_to_non_nullable
as String?,registrar: freezed == registrar ? _self.registrar : registrar // ignore: cast_nullable_to_non_nullable
as String?,registrarUrl: freezed == registrarUrl ? _self.registrarUrl : registrarUrl // ignore: cast_nullable_to_non_nullable
as String?,leadManagers: null == leadManagers ? _self._leadManagers : leadManagers // ignore: cast_nullable_to_non_nullable
as List<String>,subscriptionQib: freezed == subscriptionQib ? _self.subscriptionQib : subscriptionQib // ignore: cast_nullable_to_non_nullable
as double?,subscriptionNii: freezed == subscriptionNii ? _self.subscriptionNii : subscriptionNii // ignore: cast_nullable_to_non_nullable
as double?,subscriptionRetail: freezed == subscriptionRetail ? _self.subscriptionRetail : subscriptionRetail // ignore: cast_nullable_to_non_nullable
as double?,subscriptionEmp: freezed == subscriptionEmp ? _self.subscriptionEmp : subscriptionEmp // ignore: cast_nullable_to_non_nullable
as double?,subscriptionTotal: freezed == subscriptionTotal ? _self.subscriptionTotal : subscriptionTotal // ignore: cast_nullable_to_non_nullable
as double?,listingPrice: freezed == listingPrice ? _self.listingPrice : listingPrice // ignore: cast_nullable_to_non_nullable
as double?,listingGainPct: freezed == listingGainPct ? _self.listingGainPct : listingGainPct // ignore: cast_nullable_to_non_nullable
as double?,locked: null == locked ? _self._locked : locked // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,manual: null == manual ? _self._manual : manual // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$GmpRowModel {

 String get recordedAt;@JsonKey(fromJson: readDouble) double? get gmp; String? get slug;
/// Create a copy of GmpRowModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GmpRowModelCopyWith<GmpRowModel> get copyWith => _$GmpRowModelCopyWithImpl<GmpRowModel>(this as GmpRowModel, _$identity);

  /// Serializes this GmpRowModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GmpRowModel&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.gmp, gmp) || other.gmp == gmp)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recordedAt,gmp,slug);

@override
String toString() {
  return 'GmpRowModel(recordedAt: $recordedAt, gmp: $gmp, slug: $slug)';
}


}

/// @nodoc
abstract mixin class $GmpRowModelCopyWith<$Res>  {
  factory $GmpRowModelCopyWith(GmpRowModel value, $Res Function(GmpRowModel) _then) = _$GmpRowModelCopyWithImpl;
@useResult
$Res call({
 String recordedAt,@JsonKey(fromJson: readDouble) double? gmp, String? slug
});




}
/// @nodoc
class _$GmpRowModelCopyWithImpl<$Res>
    implements $GmpRowModelCopyWith<$Res> {
  _$GmpRowModelCopyWithImpl(this._self, this._then);

  final GmpRowModel _self;
  final $Res Function(GmpRowModel) _then;

/// Create a copy of GmpRowModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recordedAt = null,Object? gmp = freezed,Object? slug = freezed,}) {
  return _then(_self.copyWith(
recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,gmp: freezed == gmp ? _self.gmp : gmp // ignore: cast_nullable_to_non_nullable
as double?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GmpRowModel].
extension GmpRowModelPatterns on GmpRowModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GmpRowModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GmpRowModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GmpRowModel value)  $default,){
final _that = this;
switch (_that) {
case _GmpRowModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GmpRowModel value)?  $default,){
final _that = this;
switch (_that) {
case _GmpRowModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? gmp,  String? slug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GmpRowModel() when $default != null:
return $default(_that.recordedAt,_that.gmp,_that.slug);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? gmp,  String? slug)  $default,) {final _that = this;
switch (_that) {
case _GmpRowModel():
return $default(_that.recordedAt,_that.gmp,_that.slug);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? gmp,  String? slug)?  $default,) {final _that = this;
switch (_that) {
case _GmpRowModel() when $default != null:
return $default(_that.recordedAt,_that.gmp,_that.slug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GmpRowModel implements GmpRowModel {
  const _GmpRowModel({required this.recordedAt, @JsonKey(fromJson: readDouble) this.gmp, this.slug});
  factory _GmpRowModel.fromJson(Map<String, dynamic> json) => _$GmpRowModelFromJson(json);

@override final  String recordedAt;
@override@JsonKey(fromJson: readDouble) final  double? gmp;
@override final  String? slug;

/// Create a copy of GmpRowModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GmpRowModelCopyWith<_GmpRowModel> get copyWith => __$GmpRowModelCopyWithImpl<_GmpRowModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GmpRowModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GmpRowModel&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.gmp, gmp) || other.gmp == gmp)&&(identical(other.slug, slug) || other.slug == slug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recordedAt,gmp,slug);

@override
String toString() {
  return 'GmpRowModel(recordedAt: $recordedAt, gmp: $gmp, slug: $slug)';
}


}

/// @nodoc
abstract mixin class _$GmpRowModelCopyWith<$Res> implements $GmpRowModelCopyWith<$Res> {
  factory _$GmpRowModelCopyWith(_GmpRowModel value, $Res Function(_GmpRowModel) _then) = __$GmpRowModelCopyWithImpl;
@override @useResult
$Res call({
 String recordedAt,@JsonKey(fromJson: readDouble) double? gmp, String? slug
});




}
/// @nodoc
class __$GmpRowModelCopyWithImpl<$Res>
    implements _$GmpRowModelCopyWith<$Res> {
  __$GmpRowModelCopyWithImpl(this._self, this._then);

  final _GmpRowModel _self;
  final $Res Function(_GmpRowModel) _then;

/// Create a copy of GmpRowModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recordedAt = null,Object? gmp = freezed,Object? slug = freezed,}) {
  return _then(_GmpRowModel(
recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,gmp: freezed == gmp ? _self.gmp : gmp // ignore: cast_nullable_to_non_nullable
as double?,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SubscriptionRowModel {

 String get recordedAt;@JsonKey(fromJson: readDouble) double? get qib;@JsonKey(fromJson: readDouble) double? get nii;@JsonKey(fromJson: readDouble) double? get retail;@JsonKey(fromJson: readDouble) double? get total;
/// Create a copy of SubscriptionRowModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionRowModelCopyWith<SubscriptionRowModel> get copyWith => _$SubscriptionRowModelCopyWithImpl<SubscriptionRowModel>(this as SubscriptionRowModel, _$identity);

  /// Serializes this SubscriptionRowModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRowModel&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.qib, qib) || other.qib == qib)&&(identical(other.nii, nii) || other.nii == nii)&&(identical(other.retail, retail) || other.retail == retail)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recordedAt,qib,nii,retail,total);

@override
String toString() {
  return 'SubscriptionRowModel(recordedAt: $recordedAt, qib: $qib, nii: $nii, retail: $retail, total: $total)';
}


}

/// @nodoc
abstract mixin class $SubscriptionRowModelCopyWith<$Res>  {
  factory $SubscriptionRowModelCopyWith(SubscriptionRowModel value, $Res Function(SubscriptionRowModel) _then) = _$SubscriptionRowModelCopyWithImpl;
@useResult
$Res call({
 String recordedAt,@JsonKey(fromJson: readDouble) double? qib,@JsonKey(fromJson: readDouble) double? nii,@JsonKey(fromJson: readDouble) double? retail,@JsonKey(fromJson: readDouble) double? total
});




}
/// @nodoc
class _$SubscriptionRowModelCopyWithImpl<$Res>
    implements $SubscriptionRowModelCopyWith<$Res> {
  _$SubscriptionRowModelCopyWithImpl(this._self, this._then);

  final SubscriptionRowModel _self;
  final $Res Function(SubscriptionRowModel) _then;

/// Create a copy of SubscriptionRowModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recordedAt = null,Object? qib = freezed,Object? nii = freezed,Object? retail = freezed,Object? total = freezed,}) {
  return _then(_self.copyWith(
recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,qib: freezed == qib ? _self.qib : qib // ignore: cast_nullable_to_non_nullable
as double?,nii: freezed == nii ? _self.nii : nii // ignore: cast_nullable_to_non_nullable
as double?,retail: freezed == retail ? _self.retail : retail // ignore: cast_nullable_to_non_nullable
as double?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionRowModel].
extension SubscriptionRowModelPatterns on SubscriptionRowModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionRowModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionRowModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionRowModel value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionRowModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionRowModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionRowModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? qib, @JsonKey(fromJson: readDouble)  double? nii, @JsonKey(fromJson: readDouble)  double? retail, @JsonKey(fromJson: readDouble)  double? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionRowModel() when $default != null:
return $default(_that.recordedAt,_that.qib,_that.nii,_that.retail,_that.total);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? qib, @JsonKey(fromJson: readDouble)  double? nii, @JsonKey(fromJson: readDouble)  double? retail, @JsonKey(fromJson: readDouble)  double? total)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionRowModel():
return $default(_that.recordedAt,_that.qib,_that.nii,_that.retail,_that.total);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String recordedAt, @JsonKey(fromJson: readDouble)  double? qib, @JsonKey(fromJson: readDouble)  double? nii, @JsonKey(fromJson: readDouble)  double? retail, @JsonKey(fromJson: readDouble)  double? total)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionRowModel() when $default != null:
return $default(_that.recordedAt,_that.qib,_that.nii,_that.retail,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionRowModel implements SubscriptionRowModel {
  const _SubscriptionRowModel({required this.recordedAt, @JsonKey(fromJson: readDouble) this.qib, @JsonKey(fromJson: readDouble) this.nii, @JsonKey(fromJson: readDouble) this.retail, @JsonKey(fromJson: readDouble) this.total});
  factory _SubscriptionRowModel.fromJson(Map<String, dynamic> json) => _$SubscriptionRowModelFromJson(json);

@override final  String recordedAt;
@override@JsonKey(fromJson: readDouble) final  double? qib;
@override@JsonKey(fromJson: readDouble) final  double? nii;
@override@JsonKey(fromJson: readDouble) final  double? retail;
@override@JsonKey(fromJson: readDouble) final  double? total;

/// Create a copy of SubscriptionRowModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionRowModelCopyWith<_SubscriptionRowModel> get copyWith => __$SubscriptionRowModelCopyWithImpl<_SubscriptionRowModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionRowModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionRowModel&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.qib, qib) || other.qib == qib)&&(identical(other.nii, nii) || other.nii == nii)&&(identical(other.retail, retail) || other.retail == retail)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recordedAt,qib,nii,retail,total);

@override
String toString() {
  return 'SubscriptionRowModel(recordedAt: $recordedAt, qib: $qib, nii: $nii, retail: $retail, total: $total)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionRowModelCopyWith<$Res> implements $SubscriptionRowModelCopyWith<$Res> {
  factory _$SubscriptionRowModelCopyWith(_SubscriptionRowModel value, $Res Function(_SubscriptionRowModel) _then) = __$SubscriptionRowModelCopyWithImpl;
@override @useResult
$Res call({
 String recordedAt,@JsonKey(fromJson: readDouble) double? qib,@JsonKey(fromJson: readDouble) double? nii,@JsonKey(fromJson: readDouble) double? retail,@JsonKey(fromJson: readDouble) double? total
});




}
/// @nodoc
class __$SubscriptionRowModelCopyWithImpl<$Res>
    implements _$SubscriptionRowModelCopyWith<$Res> {
  __$SubscriptionRowModelCopyWithImpl(this._self, this._then);

  final _SubscriptionRowModel _self;
  final $Res Function(_SubscriptionRowModel) _then;

/// Create a copy of SubscriptionRowModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recordedAt = null,Object? qib = freezed,Object? nii = freezed,Object? retail = freezed,Object? total = freezed,}) {
  return _then(_SubscriptionRowModel(
recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,qib: freezed == qib ? _self.qib : qib // ignore: cast_nullable_to_non_nullable
as double?,nii: freezed == nii ? _self.nii : nii // ignore: cast_nullable_to_non_nullable
as double?,retail: freezed == retail ? _self.retail : retail // ignore: cast_nullable_to_non_nullable
as double?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
