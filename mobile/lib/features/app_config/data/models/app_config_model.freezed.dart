// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_config_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ThemeModel {

 String? get primary; String? get secondary; String? get fontFamily;/// "light", "dark" or "system".
 String? get mode;
/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThemeModelCopyWith<ThemeModel> get copyWith => _$ThemeModelCopyWithImpl<ThemeModel>(this as ThemeModel, _$identity);

  /// Serializes this ThemeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThemeModel&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,primary,secondary,fontFamily,mode);

@override
String toString() {
  return 'ThemeModel(primary: $primary, secondary: $secondary, fontFamily: $fontFamily, mode: $mode)';
}


}

/// @nodoc
abstract mixin class $ThemeModelCopyWith<$Res>  {
  factory $ThemeModelCopyWith(ThemeModel value, $Res Function(ThemeModel) _then) = _$ThemeModelCopyWithImpl;
@useResult
$Res call({
 String? primary, String? secondary, String? fontFamily, String? mode
});




}
/// @nodoc
class _$ThemeModelCopyWithImpl<$Res>
    implements $ThemeModelCopyWith<$Res> {
  _$ThemeModelCopyWithImpl(this._self, this._then);

  final ThemeModel _self;
  final $Res Function(ThemeModel) _then;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? primary = freezed,Object? secondary = freezed,Object? fontFamily = freezed,Object? mode = freezed,}) {
  return _then(_self.copyWith(
primary: freezed == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as String?,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as String?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ThemeModel].
extension ThemeModelPatterns on ThemeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ThemeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ThemeModel value)  $default,){
final _that = this;
switch (_that) {
case _ThemeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ThemeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? primary,  String? secondary,  String? fontFamily,  String? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that.primary,_that.secondary,_that.fontFamily,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? primary,  String? secondary,  String? fontFamily,  String? mode)  $default,) {final _that = this;
switch (_that) {
case _ThemeModel():
return $default(_that.primary,_that.secondary,_that.fontFamily,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? primary,  String? secondary,  String? fontFamily,  String? mode)?  $default,) {final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that.primary,_that.secondary,_that.fontFamily,_that.mode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ThemeModel implements ThemeModel {
  const _ThemeModel({this.primary, this.secondary, this.fontFamily, this.mode});
  factory _ThemeModel.fromJson(Map<String, dynamic> json) => _$ThemeModelFromJson(json);

@override final  String? primary;
@override final  String? secondary;
@override final  String? fontFamily;
/// "light", "dark" or "system".
@override final  String? mode;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ThemeModelCopyWith<_ThemeModel> get copyWith => __$ThemeModelCopyWithImpl<_ThemeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ThemeModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ThemeModel&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,primary,secondary,fontFamily,mode);

@override
String toString() {
  return 'ThemeModel(primary: $primary, secondary: $secondary, fontFamily: $fontFamily, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$ThemeModelCopyWith<$Res> implements $ThemeModelCopyWith<$Res> {
  factory _$ThemeModelCopyWith(_ThemeModel value, $Res Function(_ThemeModel) _then) = __$ThemeModelCopyWithImpl;
@override @useResult
$Res call({
 String? primary, String? secondary, String? fontFamily, String? mode
});




}
/// @nodoc
class __$ThemeModelCopyWithImpl<$Res>
    implements _$ThemeModelCopyWith<$Res> {
  __$ThemeModelCopyWithImpl(this._self, this._then);

  final _ThemeModel _self;
  final $Res Function(_ThemeModel) _then;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? primary = freezed,Object? secondary = freezed,Object? fontFamily = freezed,Object? mode = freezed,}) {
  return _then(_ThemeModel(
primary: freezed == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as String?,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as String?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ScheduledThemeModel {

 String get id; String? get primary; String? get secondary; String? get fontFamily; String? get mode; DateTime? get start; DateTime? get end; String? get launcherIcon;
/// Create a copy of ScheduledThemeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduledThemeModelCopyWith<ScheduledThemeModel> get copyWith => _$ScheduledThemeModelCopyWithImpl<ScheduledThemeModel>(this as ScheduledThemeModel, _$identity);

  /// Serializes this ScheduledThemeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduledThemeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.launcherIcon, launcherIcon) || other.launcherIcon == launcherIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,primary,secondary,fontFamily,mode,start,end,launcherIcon);

@override
String toString() {
  return 'ScheduledThemeModel(id: $id, primary: $primary, secondary: $secondary, fontFamily: $fontFamily, mode: $mode, start: $start, end: $end, launcherIcon: $launcherIcon)';
}


}

/// @nodoc
abstract mixin class $ScheduledThemeModelCopyWith<$Res>  {
  factory $ScheduledThemeModelCopyWith(ScheduledThemeModel value, $Res Function(ScheduledThemeModel) _then) = _$ScheduledThemeModelCopyWithImpl;
@useResult
$Res call({
 String id, String? primary, String? secondary, String? fontFamily, String? mode, DateTime? start, DateTime? end, String? launcherIcon
});




}
/// @nodoc
class _$ScheduledThemeModelCopyWithImpl<$Res>
    implements $ScheduledThemeModelCopyWith<$Res> {
  _$ScheduledThemeModelCopyWithImpl(this._self, this._then);

  final ScheduledThemeModel _self;
  final $Res Function(ScheduledThemeModel) _then;

/// Create a copy of ScheduledThemeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? primary = freezed,Object? secondary = freezed,Object? fontFamily = freezed,Object? mode = freezed,Object? start = freezed,Object? end = freezed,Object? launcherIcon = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,primary: freezed == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as String?,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as String?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,launcherIcon: freezed == launcherIcon ? _self.launcherIcon : launcherIcon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduledThemeModel].
extension ScheduledThemeModelPatterns on ScheduledThemeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduledThemeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduledThemeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduledThemeModel value)  $default,){
final _that = this;
switch (_that) {
case _ScheduledThemeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduledThemeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduledThemeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? primary,  String? secondary,  String? fontFamily,  String? mode,  DateTime? start,  DateTime? end,  String? launcherIcon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduledThemeModel() when $default != null:
return $default(_that.id,_that.primary,_that.secondary,_that.fontFamily,_that.mode,_that.start,_that.end,_that.launcherIcon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? primary,  String? secondary,  String? fontFamily,  String? mode,  DateTime? start,  DateTime? end,  String? launcherIcon)  $default,) {final _that = this;
switch (_that) {
case _ScheduledThemeModel():
return $default(_that.id,_that.primary,_that.secondary,_that.fontFamily,_that.mode,_that.start,_that.end,_that.launcherIcon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? primary,  String? secondary,  String? fontFamily,  String? mode,  DateTime? start,  DateTime? end,  String? launcherIcon)?  $default,) {final _that = this;
switch (_that) {
case _ScheduledThemeModel() when $default != null:
return $default(_that.id,_that.primary,_that.secondary,_that.fontFamily,_that.mode,_that.start,_that.end,_that.launcherIcon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduledThemeModel implements ScheduledThemeModel {
  const _ScheduledThemeModel({required this.id, this.primary, this.secondary, this.fontFamily, this.mode, this.start, this.end, this.launcherIcon});
  factory _ScheduledThemeModel.fromJson(Map<String, dynamic> json) => _$ScheduledThemeModelFromJson(json);

@override final  String id;
@override final  String? primary;
@override final  String? secondary;
@override final  String? fontFamily;
@override final  String? mode;
@override final  DateTime? start;
@override final  DateTime? end;
@override final  String? launcherIcon;

/// Create a copy of ScheduledThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduledThemeModelCopyWith<_ScheduledThemeModel> get copyWith => __$ScheduledThemeModelCopyWithImpl<_ScheduledThemeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduledThemeModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduledThemeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.launcherIcon, launcherIcon) || other.launcherIcon == launcherIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,primary,secondary,fontFamily,mode,start,end,launcherIcon);

@override
String toString() {
  return 'ScheduledThemeModel(id: $id, primary: $primary, secondary: $secondary, fontFamily: $fontFamily, mode: $mode, start: $start, end: $end, launcherIcon: $launcherIcon)';
}


}

/// @nodoc
abstract mixin class _$ScheduledThemeModelCopyWith<$Res> implements $ScheduledThemeModelCopyWith<$Res> {
  factory _$ScheduledThemeModelCopyWith(_ScheduledThemeModel value, $Res Function(_ScheduledThemeModel) _then) = __$ScheduledThemeModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String? primary, String? secondary, String? fontFamily, String? mode, DateTime? start, DateTime? end, String? launcherIcon
});




}
/// @nodoc
class __$ScheduledThemeModelCopyWithImpl<$Res>
    implements _$ScheduledThemeModelCopyWith<$Res> {
  __$ScheduledThemeModelCopyWithImpl(this._self, this._then);

  final _ScheduledThemeModel _self;
  final $Res Function(_ScheduledThemeModel) _then;

/// Create a copy of ScheduledThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? primary = freezed,Object? secondary = freezed,Object? fontFamily = freezed,Object? mode = freezed,Object? start = freezed,Object? end = freezed,Object? launcherIcon = freezed,}) {
  return _then(_ScheduledThemeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,primary: freezed == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as String?,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as String?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,launcherIcon: freezed == launcherIcon ? _self.launcherIcon : launcherIcon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BannerModel {

 String get id; String get image; String get title; String? get subtitle; String? get deepLink;@JsonKey(fromJson: readPriority) int get priority; DateTime? get start; DateTime? get end;
/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BannerModelCopyWith<BannerModel> get copyWith => _$BannerModelCopyWithImpl<BannerModel>(this as BannerModel, _$identity);

  /// Serializes this BannerModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannerModel&&(identical(other.id, id) || other.id == id)&&(identical(other.image, image) || other.image == image)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,image,title,subtitle,deepLink,priority,start,end);

@override
String toString() {
  return 'BannerModel(id: $id, image: $image, title: $title, subtitle: $subtitle, deepLink: $deepLink, priority: $priority, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class $BannerModelCopyWith<$Res>  {
  factory $BannerModelCopyWith(BannerModel value, $Res Function(BannerModel) _then) = _$BannerModelCopyWithImpl;
@useResult
$Res call({
 String id, String image, String title, String? subtitle, String? deepLink,@JsonKey(fromJson: readPriority) int priority, DateTime? start, DateTime? end
});




}
/// @nodoc
class _$BannerModelCopyWithImpl<$Res>
    implements $BannerModelCopyWith<$Res> {
  _$BannerModelCopyWithImpl(this._self, this._then);

  final BannerModel _self;
  final $Res Function(BannerModel) _then;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? image = null,Object? title = null,Object? subtitle = freezed,Object? deepLink = freezed,Object? priority = null,Object? start = freezed,Object? end = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BannerModel].
extension BannerModelPatterns on BannerModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BannerModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BannerModel value)  $default,){
final _that = this;
switch (_that) {
case _BannerModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BannerModel value)?  $default,){
final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String image,  String title,  String? subtitle,  String? deepLink, @JsonKey(fromJson: readPriority)  int priority,  DateTime? start,  DateTime? end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
return $default(_that.id,_that.image,_that.title,_that.subtitle,_that.deepLink,_that.priority,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String image,  String title,  String? subtitle,  String? deepLink, @JsonKey(fromJson: readPriority)  int priority,  DateTime? start,  DateTime? end)  $default,) {final _that = this;
switch (_that) {
case _BannerModel():
return $default(_that.id,_that.image,_that.title,_that.subtitle,_that.deepLink,_that.priority,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String image,  String title,  String? subtitle,  String? deepLink, @JsonKey(fromJson: readPriority)  int priority,  DateTime? start,  DateTime? end)?  $default,) {final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
return $default(_that.id,_that.image,_that.title,_that.subtitle,_that.deepLink,_that.priority,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BannerModel implements BannerModel {
  const _BannerModel({required this.id, required this.image, required this.title, this.subtitle, this.deepLink, @JsonKey(fromJson: readPriority) this.priority = 100, this.start, this.end});
  factory _BannerModel.fromJson(Map<String, dynamic> json) => _$BannerModelFromJson(json);

@override final  String id;
@override final  String image;
@override final  String title;
@override final  String? subtitle;
@override final  String? deepLink;
@override@JsonKey(fromJson: readPriority) final  int priority;
@override final  DateTime? start;
@override final  DateTime? end;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BannerModelCopyWith<_BannerModel> get copyWith => __$BannerModelCopyWithImpl<_BannerModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BannerModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BannerModel&&(identical(other.id, id) || other.id == id)&&(identical(other.image, image) || other.image == image)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,image,title,subtitle,deepLink,priority,start,end);

@override
String toString() {
  return 'BannerModel(id: $id, image: $image, title: $title, subtitle: $subtitle, deepLink: $deepLink, priority: $priority, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$BannerModelCopyWith<$Res> implements $BannerModelCopyWith<$Res> {
  factory _$BannerModelCopyWith(_BannerModel value, $Res Function(_BannerModel) _then) = __$BannerModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String image, String title, String? subtitle, String? deepLink,@JsonKey(fromJson: readPriority) int priority, DateTime? start, DateTime? end
});




}
/// @nodoc
class __$BannerModelCopyWithImpl<$Res>
    implements _$BannerModelCopyWith<$Res> {
  __$BannerModelCopyWithImpl(this._self, this._then);

  final _BannerModel _self;
  final $Res Function(_BannerModel) _then;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? image = null,Object? title = null,Object? subtitle = freezed,Object? deepLink = freezed,Object? priority = null,Object? start = freezed,Object? end = freezed,}) {
  return _then(_BannerModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AnnouncementModel {

 String get id; String get title; String get message; String? get ctaLabel; String? get deepLink; DateTime? get start; DateTime? get end; bool get once;
/// Create a copy of AnnouncementModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementModelCopyWith<AnnouncementModel> get copyWith => _$AnnouncementModelCopyWithImpl<AnnouncementModel>(this as AnnouncementModel, _$identity);

  /// Serializes this AnnouncementModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.ctaLabel, ctaLabel) || other.ctaLabel == ctaLabel)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.once, once) || other.once == once));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,message,ctaLabel,deepLink,start,end,once);

@override
String toString() {
  return 'AnnouncementModel(id: $id, title: $title, message: $message, ctaLabel: $ctaLabel, deepLink: $deepLink, start: $start, end: $end, once: $once)';
}


}

/// @nodoc
abstract mixin class $AnnouncementModelCopyWith<$Res>  {
  factory $AnnouncementModelCopyWith(AnnouncementModel value, $Res Function(AnnouncementModel) _then) = _$AnnouncementModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String message, String? ctaLabel, String? deepLink, DateTime? start, DateTime? end, bool once
});




}
/// @nodoc
class _$AnnouncementModelCopyWithImpl<$Res>
    implements $AnnouncementModelCopyWith<$Res> {
  _$AnnouncementModelCopyWithImpl(this._self, this._then);

  final AnnouncementModel _self;
  final $Res Function(AnnouncementModel) _then;

/// Create a copy of AnnouncementModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? message = null,Object? ctaLabel = freezed,Object? deepLink = freezed,Object? start = freezed,Object? end = freezed,Object? once = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,ctaLabel: freezed == ctaLabel ? _self.ctaLabel : ctaLabel // ignore: cast_nullable_to_non_nullable
as String?,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,once: null == once ? _self.once : once // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AnnouncementModel].
extension AnnouncementModelPatterns on AnnouncementModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementModel value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementModel value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String message,  String? ctaLabel,  String? deepLink,  DateTime? start,  DateTime? end,  bool once)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementModel() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.ctaLabel,_that.deepLink,_that.start,_that.end,_that.once);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String message,  String? ctaLabel,  String? deepLink,  DateTime? start,  DateTime? end,  bool once)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementModel():
return $default(_that.id,_that.title,_that.message,_that.ctaLabel,_that.deepLink,_that.start,_that.end,_that.once);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String message,  String? ctaLabel,  String? deepLink,  DateTime? start,  DateTime? end,  bool once)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementModel() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.ctaLabel,_that.deepLink,_that.start,_that.end,_that.once);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementModel implements AnnouncementModel {
  const _AnnouncementModel({required this.id, required this.title, required this.message, this.ctaLabel, this.deepLink, this.start, this.end, this.once = true});
  factory _AnnouncementModel.fromJson(Map<String, dynamic> json) => _$AnnouncementModelFromJson(json);

@override final  String id;
@override final  String title;
@override final  String message;
@override final  String? ctaLabel;
@override final  String? deepLink;
@override final  DateTime? start;
@override final  DateTime? end;
@override@JsonKey() final  bool once;

/// Create a copy of AnnouncementModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementModelCopyWith<_AnnouncementModel> get copyWith => __$AnnouncementModelCopyWithImpl<_AnnouncementModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.ctaLabel, ctaLabel) || other.ctaLabel == ctaLabel)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.once, once) || other.once == once));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,message,ctaLabel,deepLink,start,end,once);

@override
String toString() {
  return 'AnnouncementModel(id: $id, title: $title, message: $message, ctaLabel: $ctaLabel, deepLink: $deepLink, start: $start, end: $end, once: $once)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementModelCopyWith<$Res> implements $AnnouncementModelCopyWith<$Res> {
  factory _$AnnouncementModelCopyWith(_AnnouncementModel value, $Res Function(_AnnouncementModel) _then) = __$AnnouncementModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String message, String? ctaLabel, String? deepLink, DateTime? start, DateTime? end, bool once
});




}
/// @nodoc
class __$AnnouncementModelCopyWithImpl<$Res>
    implements _$AnnouncementModelCopyWith<$Res> {
  __$AnnouncementModelCopyWithImpl(this._self, this._then);

  final _AnnouncementModel _self;
  final $Res Function(_AnnouncementModel) _then;

/// Create a copy of AnnouncementModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? message = null,Object? ctaLabel = freezed,Object? deepLink = freezed,Object? start = freezed,Object? end = freezed,Object? once = null,}) {
  return _then(_AnnouncementModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,ctaLabel: freezed == ctaLabel ? _self.ctaLabel : ctaLabel // ignore: cast_nullable_to_non_nullable
as String?,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,once: null == once ? _self.once : once // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$OnboardingSlideModel {

 String get title; String get body; String? get image;
/// Create a copy of OnboardingSlideModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingSlideModelCopyWith<OnboardingSlideModel> get copyWith => _$OnboardingSlideModelCopyWithImpl<OnboardingSlideModel>(this as OnboardingSlideModel, _$identity);

  /// Serializes this OnboardingSlideModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSlideModel&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,body,image);

@override
String toString() {
  return 'OnboardingSlideModel(title: $title, body: $body, image: $image)';
}


}

/// @nodoc
abstract mixin class $OnboardingSlideModelCopyWith<$Res>  {
  factory $OnboardingSlideModelCopyWith(OnboardingSlideModel value, $Res Function(OnboardingSlideModel) _then) = _$OnboardingSlideModelCopyWithImpl;
@useResult
$Res call({
 String title, String body, String? image
});




}
/// @nodoc
class _$OnboardingSlideModelCopyWithImpl<$Res>
    implements $OnboardingSlideModelCopyWith<$Res> {
  _$OnboardingSlideModelCopyWithImpl(this._self, this._then);

  final OnboardingSlideModel _self;
  final $Res Function(OnboardingSlideModel) _then;

/// Create a copy of OnboardingSlideModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? body = null,Object? image = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingSlideModel].
extension OnboardingSlideModelPatterns on OnboardingSlideModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingSlideModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingSlideModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingSlideModel value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingSlideModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingSlideModel value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingSlideModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String body,  String? image)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingSlideModel() when $default != null:
return $default(_that.title,_that.body,_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String body,  String? image)  $default,) {final _that = this;
switch (_that) {
case _OnboardingSlideModel():
return $default(_that.title,_that.body,_that.image);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String body,  String? image)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingSlideModel() when $default != null:
return $default(_that.title,_that.body,_that.image);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OnboardingSlideModel implements OnboardingSlideModel {
  const _OnboardingSlideModel({required this.title, required this.body, this.image});
  factory _OnboardingSlideModel.fromJson(Map<String, dynamic> json) => _$OnboardingSlideModelFromJson(json);

@override final  String title;
@override final  String body;
@override final  String? image;

/// Create a copy of OnboardingSlideModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingSlideModelCopyWith<_OnboardingSlideModel> get copyWith => __$OnboardingSlideModelCopyWithImpl<_OnboardingSlideModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OnboardingSlideModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingSlideModel&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,body,image);

@override
String toString() {
  return 'OnboardingSlideModel(title: $title, body: $body, image: $image)';
}


}

/// @nodoc
abstract mixin class _$OnboardingSlideModelCopyWith<$Res> implements $OnboardingSlideModelCopyWith<$Res> {
  factory _$OnboardingSlideModelCopyWith(_OnboardingSlideModel value, $Res Function(_OnboardingSlideModel) _then) = __$OnboardingSlideModelCopyWithImpl;
@override @useResult
$Res call({
 String title, String body, String? image
});




}
/// @nodoc
class __$OnboardingSlideModelCopyWithImpl<$Res>
    implements _$OnboardingSlideModelCopyWith<$Res> {
  __$OnboardingSlideModelCopyWithImpl(this._self, this._then);

  final _OnboardingSlideModel _self;
  final $Res Function(_OnboardingSlideModel) _then;

/// Create a copy of OnboardingSlideModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? body = null,Object? image = freezed,}) {
  return _then(_OnboardingSlideModel(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HomeSectionModel {

 String get id; bool get visible; String? get flag;
/// Create a copy of HomeSectionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeSectionModelCopyWith<HomeSectionModel> get copyWith => _$HomeSectionModelCopyWithImpl<HomeSectionModel>(this as HomeSectionModel, _$identity);

  /// Serializes this HomeSectionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeSectionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.flag, flag) || other.flag == flag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,visible,flag);

@override
String toString() {
  return 'HomeSectionModel(id: $id, visible: $visible, flag: $flag)';
}


}

/// @nodoc
abstract mixin class $HomeSectionModelCopyWith<$Res>  {
  factory $HomeSectionModelCopyWith(HomeSectionModel value, $Res Function(HomeSectionModel) _then) = _$HomeSectionModelCopyWithImpl;
@useResult
$Res call({
 String id, bool visible, String? flag
});




}
/// @nodoc
class _$HomeSectionModelCopyWithImpl<$Res>
    implements $HomeSectionModelCopyWith<$Res> {
  _$HomeSectionModelCopyWithImpl(this._self, this._then);

  final HomeSectionModel _self;
  final $Res Function(HomeSectionModel) _then;

/// Create a copy of HomeSectionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? visible = null,Object? flag = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeSectionModel].
extension HomeSectionModelPatterns on HomeSectionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeSectionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeSectionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeSectionModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeSectionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeSectionModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeSectionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool visible,  String? flag)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeSectionModel() when $default != null:
return $default(_that.id,_that.visible,_that.flag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool visible,  String? flag)  $default,) {final _that = this;
switch (_that) {
case _HomeSectionModel():
return $default(_that.id,_that.visible,_that.flag);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool visible,  String? flag)?  $default,) {final _that = this;
switch (_that) {
case _HomeSectionModel() when $default != null:
return $default(_that.id,_that.visible,_that.flag);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeSectionModel implements HomeSectionModel {
  const _HomeSectionModel({required this.id, this.visible = true, this.flag});
  factory _HomeSectionModel.fromJson(Map<String, dynamic> json) => _$HomeSectionModelFromJson(json);

@override final  String id;
@override@JsonKey() final  bool visible;
@override final  String? flag;

/// Create a copy of HomeSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeSectionModelCopyWith<_HomeSectionModel> get copyWith => __$HomeSectionModelCopyWithImpl<_HomeSectionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeSectionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeSectionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.flag, flag) || other.flag == flag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,visible,flag);

@override
String toString() {
  return 'HomeSectionModel(id: $id, visible: $visible, flag: $flag)';
}


}

/// @nodoc
abstract mixin class _$HomeSectionModelCopyWith<$Res> implements $HomeSectionModelCopyWith<$Res> {
  factory _$HomeSectionModelCopyWith(_HomeSectionModel value, $Res Function(_HomeSectionModel) _then) = __$HomeSectionModelCopyWithImpl;
@override @useResult
$Res call({
 String id, bool visible, String? flag
});




}
/// @nodoc
class __$HomeSectionModelCopyWithImpl<$Res>
    implements _$HomeSectionModelCopyWith<$Res> {
  __$HomeSectionModelCopyWithImpl(this._self, this._then);

  final _HomeSectionModel _self;
  final $Res Function(_HomeSectionModel) _then;

/// Create a copy of HomeSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? visible = null,Object? flag = freezed,}) {
  return _then(_HomeSectionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,flag: freezed == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StoreUrlsModel {

 String? get android; String? get ios;
/// Create a copy of StoreUrlsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreUrlsModelCopyWith<StoreUrlsModel> get copyWith => _$StoreUrlsModelCopyWithImpl<StoreUrlsModel>(this as StoreUrlsModel, _$identity);

  /// Serializes this StoreUrlsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreUrlsModel&&(identical(other.android, android) || other.android == android)&&(identical(other.ios, ios) || other.ios == ios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,android,ios);

@override
String toString() {
  return 'StoreUrlsModel(android: $android, ios: $ios)';
}


}

/// @nodoc
abstract mixin class $StoreUrlsModelCopyWith<$Res>  {
  factory $StoreUrlsModelCopyWith(StoreUrlsModel value, $Res Function(StoreUrlsModel) _then) = _$StoreUrlsModelCopyWithImpl;
@useResult
$Res call({
 String? android, String? ios
});




}
/// @nodoc
class _$StoreUrlsModelCopyWithImpl<$Res>
    implements $StoreUrlsModelCopyWith<$Res> {
  _$StoreUrlsModelCopyWithImpl(this._self, this._then);

  final StoreUrlsModel _self;
  final $Res Function(StoreUrlsModel) _then;

/// Create a copy of StoreUrlsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? android = freezed,Object? ios = freezed,}) {
  return _then(_self.copyWith(
android: freezed == android ? _self.android : android // ignore: cast_nullable_to_non_nullable
as String?,ios: freezed == ios ? _self.ios : ios // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreUrlsModel].
extension StoreUrlsModelPatterns on StoreUrlsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreUrlsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreUrlsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreUrlsModel value)  $default,){
final _that = this;
switch (_that) {
case _StoreUrlsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreUrlsModel value)?  $default,){
final _that = this;
switch (_that) {
case _StoreUrlsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? android,  String? ios)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreUrlsModel() when $default != null:
return $default(_that.android,_that.ios);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? android,  String? ios)  $default,) {final _that = this;
switch (_that) {
case _StoreUrlsModel():
return $default(_that.android,_that.ios);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? android,  String? ios)?  $default,) {final _that = this;
switch (_that) {
case _StoreUrlsModel() when $default != null:
return $default(_that.android,_that.ios);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoreUrlsModel implements StoreUrlsModel {
  const _StoreUrlsModel({this.android, this.ios});
  factory _StoreUrlsModel.fromJson(Map<String, dynamic> json) => _$StoreUrlsModelFromJson(json);

@override final  String? android;
@override final  String? ios;

/// Create a copy of StoreUrlsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreUrlsModelCopyWith<_StoreUrlsModel> get copyWith => __$StoreUrlsModelCopyWithImpl<_StoreUrlsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoreUrlsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreUrlsModel&&(identical(other.android, android) || other.android == android)&&(identical(other.ios, ios) || other.ios == ios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,android,ios);

@override
String toString() {
  return 'StoreUrlsModel(android: $android, ios: $ios)';
}


}

/// @nodoc
abstract mixin class _$StoreUrlsModelCopyWith<$Res> implements $StoreUrlsModelCopyWith<$Res> {
  factory _$StoreUrlsModelCopyWith(_StoreUrlsModel value, $Res Function(_StoreUrlsModel) _then) = __$StoreUrlsModelCopyWithImpl;
@override @useResult
$Res call({
 String? android, String? ios
});




}
/// @nodoc
class __$StoreUrlsModelCopyWithImpl<$Res>
    implements _$StoreUrlsModelCopyWith<$Res> {
  __$StoreUrlsModelCopyWithImpl(this._self, this._then);

  final _StoreUrlsModel _self;
  final $Res Function(_StoreUrlsModel) _then;

/// Create a copy of StoreUrlsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? android = freezed,Object? ios = freezed,}) {
  return _then(_StoreUrlsModel(
android: freezed == android ? _self.android : android // ignore: cast_nullable_to_non_nullable
as String?,ios: freezed == ios ? _self.ios : ios // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MaintenanceModel {

 bool get enabled; String? get title; String? get message;
/// Create a copy of MaintenanceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaintenanceModelCopyWith<MaintenanceModel> get copyWith => _$MaintenanceModelCopyWithImpl<MaintenanceModel>(this as MaintenanceModel, _$identity);

  /// Serializes this MaintenanceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaintenanceModel&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,title,message);

@override
String toString() {
  return 'MaintenanceModel(enabled: $enabled, title: $title, message: $message)';
}


}

/// @nodoc
abstract mixin class $MaintenanceModelCopyWith<$Res>  {
  factory $MaintenanceModelCopyWith(MaintenanceModel value, $Res Function(MaintenanceModel) _then) = _$MaintenanceModelCopyWithImpl;
@useResult
$Res call({
 bool enabled, String? title, String? message
});




}
/// @nodoc
class _$MaintenanceModelCopyWithImpl<$Res>
    implements $MaintenanceModelCopyWith<$Res> {
  _$MaintenanceModelCopyWithImpl(this._self, this._then);

  final MaintenanceModel _self;
  final $Res Function(MaintenanceModel) _then;

/// Create a copy of MaintenanceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? title = freezed,Object? message = freezed,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MaintenanceModel].
extension MaintenanceModelPatterns on MaintenanceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MaintenanceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MaintenanceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MaintenanceModel value)  $default,){
final _that = this;
switch (_that) {
case _MaintenanceModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MaintenanceModel value)?  $default,){
final _that = this;
switch (_that) {
case _MaintenanceModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  String? title,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MaintenanceModel() when $default != null:
return $default(_that.enabled,_that.title,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  String? title,  String? message)  $default,) {final _that = this;
switch (_that) {
case _MaintenanceModel():
return $default(_that.enabled,_that.title,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  String? title,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _MaintenanceModel() when $default != null:
return $default(_that.enabled,_that.title,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MaintenanceModel implements MaintenanceModel {
  const _MaintenanceModel({this.enabled = false, this.title, this.message});
  factory _MaintenanceModel.fromJson(Map<String, dynamic> json) => _$MaintenanceModelFromJson(json);

@override@JsonKey() final  bool enabled;
@override final  String? title;
@override final  String? message;

/// Create a copy of MaintenanceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaintenanceModelCopyWith<_MaintenanceModel> get copyWith => __$MaintenanceModelCopyWithImpl<_MaintenanceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MaintenanceModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaintenanceModel&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,title,message);

@override
String toString() {
  return 'MaintenanceModel(enabled: $enabled, title: $title, message: $message)';
}


}

/// @nodoc
abstract mixin class _$MaintenanceModelCopyWith<$Res> implements $MaintenanceModelCopyWith<$Res> {
  factory _$MaintenanceModelCopyWith(_MaintenanceModel value, $Res Function(_MaintenanceModel) _then) = __$MaintenanceModelCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, String? title, String? message
});




}
/// @nodoc
class __$MaintenanceModelCopyWithImpl<$Res>
    implements _$MaintenanceModelCopyWith<$Res> {
  __$MaintenanceModelCopyWithImpl(this._self, this._then);

  final _MaintenanceModel _self;
  final $Res Function(_MaintenanceModel) _then;

/// Create a copy of MaintenanceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? title = freezed,Object? message = freezed,}) {
  return _then(_MaintenanceModel(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppConfigModel {

 int get schemaVersion; String? get appLogo; String? get splashImage; ThemeModel get theme; List<ScheduledThemeModel> get festivalThemes; String? get launcherIcon; List<BannerModel> get banners; Map<String, bool> get featureFlags; String? get minAppVersion; String? get latestAppVersion; StoreUrlsModel get storeUrls; MaintenanceModel get maintenance; AnnouncementModel? get announcement; Map<String, Map<String, String>> get texts; List<OnboardingSlideModel> get onboarding; List<HomeSectionModel> get homeSections;
/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppConfigModelCopyWith<AppConfigModel> get copyWith => _$AppConfigModelCopyWithImpl<AppConfigModel>(this as AppConfigModel, _$identity);

  /// Serializes this AppConfigModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppConfigModel&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.appLogo, appLogo) || other.appLogo == appLogo)&&(identical(other.splashImage, splashImage) || other.splashImage == splashImage)&&(identical(other.theme, theme) || other.theme == theme)&&const DeepCollectionEquality().equals(other.festivalThemes, festivalThemes)&&(identical(other.launcherIcon, launcherIcon) || other.launcherIcon == launcherIcon)&&const DeepCollectionEquality().equals(other.banners, banners)&&const DeepCollectionEquality().equals(other.featureFlags, featureFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.latestAppVersion, latestAppVersion) || other.latestAppVersion == latestAppVersion)&&(identical(other.storeUrls, storeUrls) || other.storeUrls == storeUrls)&&(identical(other.maintenance, maintenance) || other.maintenance == maintenance)&&(identical(other.announcement, announcement) || other.announcement == announcement)&&const DeepCollectionEquality().equals(other.texts, texts)&&const DeepCollectionEquality().equals(other.onboarding, onboarding)&&const DeepCollectionEquality().equals(other.homeSections, homeSections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,appLogo,splashImage,theme,const DeepCollectionEquality().hash(festivalThemes),launcherIcon,const DeepCollectionEquality().hash(banners),const DeepCollectionEquality().hash(featureFlags),minAppVersion,latestAppVersion,storeUrls,maintenance,announcement,const DeepCollectionEquality().hash(texts),const DeepCollectionEquality().hash(onboarding),const DeepCollectionEquality().hash(homeSections));

@override
String toString() {
  return 'AppConfigModel(schemaVersion: $schemaVersion, appLogo: $appLogo, splashImage: $splashImage, theme: $theme, festivalThemes: $festivalThemes, launcherIcon: $launcherIcon, banners: $banners, featureFlags: $featureFlags, minAppVersion: $minAppVersion, latestAppVersion: $latestAppVersion, storeUrls: $storeUrls, maintenance: $maintenance, announcement: $announcement, texts: $texts, onboarding: $onboarding, homeSections: $homeSections)';
}


}

/// @nodoc
abstract mixin class $AppConfigModelCopyWith<$Res>  {
  factory $AppConfigModelCopyWith(AppConfigModel value, $Res Function(AppConfigModel) _then) = _$AppConfigModelCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, String? appLogo, String? splashImage, ThemeModel theme, List<ScheduledThemeModel> festivalThemes, String? launcherIcon, List<BannerModel> banners, Map<String, bool> featureFlags, String? minAppVersion, String? latestAppVersion, StoreUrlsModel storeUrls, MaintenanceModel maintenance, AnnouncementModel? announcement, Map<String, Map<String, String>> texts, List<OnboardingSlideModel> onboarding, List<HomeSectionModel> homeSections
});


$ThemeModelCopyWith<$Res> get theme;$StoreUrlsModelCopyWith<$Res> get storeUrls;$MaintenanceModelCopyWith<$Res> get maintenance;$AnnouncementModelCopyWith<$Res>? get announcement;

}
/// @nodoc
class _$AppConfigModelCopyWithImpl<$Res>
    implements $AppConfigModelCopyWith<$Res> {
  _$AppConfigModelCopyWithImpl(this._self, this._then);

  final AppConfigModel _self;
  final $Res Function(AppConfigModel) _then;

/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? appLogo = freezed,Object? splashImage = freezed,Object? theme = null,Object? festivalThemes = null,Object? launcherIcon = freezed,Object? banners = null,Object? featureFlags = null,Object? minAppVersion = freezed,Object? latestAppVersion = freezed,Object? storeUrls = null,Object? maintenance = null,Object? announcement = freezed,Object? texts = null,Object? onboarding = null,Object? homeSections = null,}) {
  return _then(_self.copyWith(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,appLogo: freezed == appLogo ? _self.appLogo : appLogo // ignore: cast_nullable_to_non_nullable
as String?,splashImage: freezed == splashImage ? _self.splashImage : splashImage // ignore: cast_nullable_to_non_nullable
as String?,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemeModel,festivalThemes: null == festivalThemes ? _self.festivalThemes : festivalThemes // ignore: cast_nullable_to_non_nullable
as List<ScheduledThemeModel>,launcherIcon: freezed == launcherIcon ? _self.launcherIcon : launcherIcon // ignore: cast_nullable_to_non_nullable
as String?,banners: null == banners ? _self.banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,featureFlags: null == featureFlags ? _self.featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,latestAppVersion: freezed == latestAppVersion ? _self.latestAppVersion : latestAppVersion // ignore: cast_nullable_to_non_nullable
as String?,storeUrls: null == storeUrls ? _self.storeUrls : storeUrls // ignore: cast_nullable_to_non_nullable
as StoreUrlsModel,maintenance: null == maintenance ? _self.maintenance : maintenance // ignore: cast_nullable_to_non_nullable
as MaintenanceModel,announcement: freezed == announcement ? _self.announcement : announcement // ignore: cast_nullable_to_non_nullable
as AnnouncementModel?,texts: null == texts ? _self.texts : texts // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,onboarding: null == onboarding ? _self.onboarding : onboarding // ignore: cast_nullable_to_non_nullable
as List<OnboardingSlideModel>,homeSections: null == homeSections ? _self.homeSections : homeSections // ignore: cast_nullable_to_non_nullable
as List<HomeSectionModel>,
  ));
}
/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ThemeModelCopyWith<$Res> get theme {
  
  return $ThemeModelCopyWith<$Res>(_self.theme, (value) {
    return _then(_self.copyWith(theme: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoreUrlsModelCopyWith<$Res> get storeUrls {
  
  return $StoreUrlsModelCopyWith<$Res>(_self.storeUrls, (value) {
    return _then(_self.copyWith(storeUrls: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceModelCopyWith<$Res> get maintenance {
  
  return $MaintenanceModelCopyWith<$Res>(_self.maintenance, (value) {
    return _then(_self.copyWith(maintenance: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementModelCopyWith<$Res>? get announcement {
    if (_self.announcement == null) {
    return null;
  }

  return $AnnouncementModelCopyWith<$Res>(_self.announcement!, (value) {
    return _then(_self.copyWith(announcement: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppConfigModel].
extension AppConfigModelPatterns on AppConfigModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppConfigModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppConfigModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppConfigModel value)  $default,){
final _that = this;
switch (_that) {
case _AppConfigModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppConfigModel value)?  $default,){
final _that = this;
switch (_that) {
case _AppConfigModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  String? appLogo,  String? splashImage,  ThemeModel theme,  List<ScheduledThemeModel> festivalThemes,  String? launcherIcon,  List<BannerModel> banners,  Map<String, bool> featureFlags,  String? minAppVersion,  String? latestAppVersion,  StoreUrlsModel storeUrls,  MaintenanceModel maintenance,  AnnouncementModel? announcement,  Map<String, Map<String, String>> texts,  List<OnboardingSlideModel> onboarding,  List<HomeSectionModel> homeSections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppConfigModel() when $default != null:
return $default(_that.schemaVersion,_that.appLogo,_that.splashImage,_that.theme,_that.festivalThemes,_that.launcherIcon,_that.banners,_that.featureFlags,_that.minAppVersion,_that.latestAppVersion,_that.storeUrls,_that.maintenance,_that.announcement,_that.texts,_that.onboarding,_that.homeSections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  String? appLogo,  String? splashImage,  ThemeModel theme,  List<ScheduledThemeModel> festivalThemes,  String? launcherIcon,  List<BannerModel> banners,  Map<String, bool> featureFlags,  String? minAppVersion,  String? latestAppVersion,  StoreUrlsModel storeUrls,  MaintenanceModel maintenance,  AnnouncementModel? announcement,  Map<String, Map<String, String>> texts,  List<OnboardingSlideModel> onboarding,  List<HomeSectionModel> homeSections)  $default,) {final _that = this;
switch (_that) {
case _AppConfigModel():
return $default(_that.schemaVersion,_that.appLogo,_that.splashImage,_that.theme,_that.festivalThemes,_that.launcherIcon,_that.banners,_that.featureFlags,_that.minAppVersion,_that.latestAppVersion,_that.storeUrls,_that.maintenance,_that.announcement,_that.texts,_that.onboarding,_that.homeSections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  String? appLogo,  String? splashImage,  ThemeModel theme,  List<ScheduledThemeModel> festivalThemes,  String? launcherIcon,  List<BannerModel> banners,  Map<String, bool> featureFlags,  String? minAppVersion,  String? latestAppVersion,  StoreUrlsModel storeUrls,  MaintenanceModel maintenance,  AnnouncementModel? announcement,  Map<String, Map<String, String>> texts,  List<OnboardingSlideModel> onboarding,  List<HomeSectionModel> homeSections)?  $default,) {final _that = this;
switch (_that) {
case _AppConfigModel() when $default != null:
return $default(_that.schemaVersion,_that.appLogo,_that.splashImage,_that.theme,_that.festivalThemes,_that.launcherIcon,_that.banners,_that.featureFlags,_that.minAppVersion,_that.latestAppVersion,_that.storeUrls,_that.maintenance,_that.announcement,_that.texts,_that.onboarding,_that.homeSections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppConfigModel implements AppConfigModel {
  const _AppConfigModel({required this.schemaVersion, this.appLogo, this.splashImage, this.theme = const ThemeModel(), final  List<ScheduledThemeModel> festivalThemes = const <ScheduledThemeModel>[], this.launcherIcon, final  List<BannerModel> banners = const <BannerModel>[], final  Map<String, bool> featureFlags = const <String, bool>{}, this.minAppVersion, this.latestAppVersion, this.storeUrls = const StoreUrlsModel(), this.maintenance = const MaintenanceModel(), this.announcement, final  Map<String, Map<String, String>> texts = const <String, Map<String, String>>{}, final  List<OnboardingSlideModel> onboarding = const <OnboardingSlideModel>[], final  List<HomeSectionModel> homeSections = const <HomeSectionModel>[]}): _festivalThemes = festivalThemes,_banners = banners,_featureFlags = featureFlags,_texts = texts,_onboarding = onboarding,_homeSections = homeSections;
  factory _AppConfigModel.fromJson(Map<String, dynamic> json) => _$AppConfigModelFromJson(json);

@override final  int schemaVersion;
@override final  String? appLogo;
@override final  String? splashImage;
@override@JsonKey() final  ThemeModel theme;
 final  List<ScheduledThemeModel> _festivalThemes;
@override@JsonKey() List<ScheduledThemeModel> get festivalThemes {
  if (_festivalThemes is EqualUnmodifiableListView) return _festivalThemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_festivalThemes);
}

@override final  String? launcherIcon;
 final  List<BannerModel> _banners;
@override@JsonKey() List<BannerModel> get banners {
  if (_banners is EqualUnmodifiableListView) return _banners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_banners);
}

 final  Map<String, bool> _featureFlags;
@override@JsonKey() Map<String, bool> get featureFlags {
  if (_featureFlags is EqualUnmodifiableMapView) return _featureFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_featureFlags);
}

@override final  String? minAppVersion;
@override final  String? latestAppVersion;
@override@JsonKey() final  StoreUrlsModel storeUrls;
@override@JsonKey() final  MaintenanceModel maintenance;
@override final  AnnouncementModel? announcement;
 final  Map<String, Map<String, String>> _texts;
@override@JsonKey() Map<String, Map<String, String>> get texts {
  if (_texts is EqualUnmodifiableMapView) return _texts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_texts);
}

 final  List<OnboardingSlideModel> _onboarding;
@override@JsonKey() List<OnboardingSlideModel> get onboarding {
  if (_onboarding is EqualUnmodifiableListView) return _onboarding;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_onboarding);
}

 final  List<HomeSectionModel> _homeSections;
@override@JsonKey() List<HomeSectionModel> get homeSections {
  if (_homeSections is EqualUnmodifiableListView) return _homeSections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_homeSections);
}


/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppConfigModelCopyWith<_AppConfigModel> get copyWith => __$AppConfigModelCopyWithImpl<_AppConfigModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppConfigModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppConfigModel&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.appLogo, appLogo) || other.appLogo == appLogo)&&(identical(other.splashImage, splashImage) || other.splashImage == splashImage)&&(identical(other.theme, theme) || other.theme == theme)&&const DeepCollectionEquality().equals(other._festivalThemes, _festivalThemes)&&(identical(other.launcherIcon, launcherIcon) || other.launcherIcon == launcherIcon)&&const DeepCollectionEquality().equals(other._banners, _banners)&&const DeepCollectionEquality().equals(other._featureFlags, _featureFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.latestAppVersion, latestAppVersion) || other.latestAppVersion == latestAppVersion)&&(identical(other.storeUrls, storeUrls) || other.storeUrls == storeUrls)&&(identical(other.maintenance, maintenance) || other.maintenance == maintenance)&&(identical(other.announcement, announcement) || other.announcement == announcement)&&const DeepCollectionEquality().equals(other._texts, _texts)&&const DeepCollectionEquality().equals(other._onboarding, _onboarding)&&const DeepCollectionEquality().equals(other._homeSections, _homeSections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,appLogo,splashImage,theme,const DeepCollectionEquality().hash(_festivalThemes),launcherIcon,const DeepCollectionEquality().hash(_banners),const DeepCollectionEquality().hash(_featureFlags),minAppVersion,latestAppVersion,storeUrls,maintenance,announcement,const DeepCollectionEquality().hash(_texts),const DeepCollectionEquality().hash(_onboarding),const DeepCollectionEquality().hash(_homeSections));

@override
String toString() {
  return 'AppConfigModel(schemaVersion: $schemaVersion, appLogo: $appLogo, splashImage: $splashImage, theme: $theme, festivalThemes: $festivalThemes, launcherIcon: $launcherIcon, banners: $banners, featureFlags: $featureFlags, minAppVersion: $minAppVersion, latestAppVersion: $latestAppVersion, storeUrls: $storeUrls, maintenance: $maintenance, announcement: $announcement, texts: $texts, onboarding: $onboarding, homeSections: $homeSections)';
}


}

/// @nodoc
abstract mixin class _$AppConfigModelCopyWith<$Res> implements $AppConfigModelCopyWith<$Res> {
  factory _$AppConfigModelCopyWith(_AppConfigModel value, $Res Function(_AppConfigModel) _then) = __$AppConfigModelCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, String? appLogo, String? splashImage, ThemeModel theme, List<ScheduledThemeModel> festivalThemes, String? launcherIcon, List<BannerModel> banners, Map<String, bool> featureFlags, String? minAppVersion, String? latestAppVersion, StoreUrlsModel storeUrls, MaintenanceModel maintenance, AnnouncementModel? announcement, Map<String, Map<String, String>> texts, List<OnboardingSlideModel> onboarding, List<HomeSectionModel> homeSections
});


@override $ThemeModelCopyWith<$Res> get theme;@override $StoreUrlsModelCopyWith<$Res> get storeUrls;@override $MaintenanceModelCopyWith<$Res> get maintenance;@override $AnnouncementModelCopyWith<$Res>? get announcement;

}
/// @nodoc
class __$AppConfigModelCopyWithImpl<$Res>
    implements _$AppConfigModelCopyWith<$Res> {
  __$AppConfigModelCopyWithImpl(this._self, this._then);

  final _AppConfigModel _self;
  final $Res Function(_AppConfigModel) _then;

/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? appLogo = freezed,Object? splashImage = freezed,Object? theme = null,Object? festivalThemes = null,Object? launcherIcon = freezed,Object? banners = null,Object? featureFlags = null,Object? minAppVersion = freezed,Object? latestAppVersion = freezed,Object? storeUrls = null,Object? maintenance = null,Object? announcement = freezed,Object? texts = null,Object? onboarding = null,Object? homeSections = null,}) {
  return _then(_AppConfigModel(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,appLogo: freezed == appLogo ? _self.appLogo : appLogo // ignore: cast_nullable_to_non_nullable
as String?,splashImage: freezed == splashImage ? _self.splashImage : splashImage // ignore: cast_nullable_to_non_nullable
as String?,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemeModel,festivalThemes: null == festivalThemes ? _self._festivalThemes : festivalThemes // ignore: cast_nullable_to_non_nullable
as List<ScheduledThemeModel>,launcherIcon: freezed == launcherIcon ? _self.launcherIcon : launcherIcon // ignore: cast_nullable_to_non_nullable
as String?,banners: null == banners ? _self._banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,featureFlags: null == featureFlags ? _self._featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,latestAppVersion: freezed == latestAppVersion ? _self.latestAppVersion : latestAppVersion // ignore: cast_nullable_to_non_nullable
as String?,storeUrls: null == storeUrls ? _self.storeUrls : storeUrls // ignore: cast_nullable_to_non_nullable
as StoreUrlsModel,maintenance: null == maintenance ? _self.maintenance : maintenance // ignore: cast_nullable_to_non_nullable
as MaintenanceModel,announcement: freezed == announcement ? _self.announcement : announcement // ignore: cast_nullable_to_non_nullable
as AnnouncementModel?,texts: null == texts ? _self._texts : texts // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,onboarding: null == onboarding ? _self._onboarding : onboarding // ignore: cast_nullable_to_non_nullable
as List<OnboardingSlideModel>,homeSections: null == homeSections ? _self._homeSections : homeSections // ignore: cast_nullable_to_non_nullable
as List<HomeSectionModel>,
  ));
}

/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ThemeModelCopyWith<$Res> get theme {
  
  return $ThemeModelCopyWith<$Res>(_self.theme, (value) {
    return _then(_self.copyWith(theme: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoreUrlsModelCopyWith<$Res> get storeUrls {
  
  return $StoreUrlsModelCopyWith<$Res>(_self.storeUrls, (value) {
    return _then(_self.copyWith(storeUrls: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MaintenanceModelCopyWith<$Res> get maintenance {
  
  return $MaintenanceModelCopyWith<$Res>(_self.maintenance, (value) {
    return _then(_self.copyWith(maintenance: value));
  });
}/// Create a copy of AppConfigModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementModelCopyWith<$Res>? get announcement {
    if (_self.announcement == null) {
    return null;
  }

  return $AnnouncementModelCopyWith<$Res>(_self.announcement!, (value) {
    return _then(_self.copyWith(announcement: value));
  });
}
}

// dart format on
