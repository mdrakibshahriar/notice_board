// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesViewState {

 NoticesFeed get feed; NoticeFilter get selectedFilter; bool get isMarkingAllRead; bool get hasPendingReadSaves;
/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesViewStateCopyWith<NoticesViewState> get copyWith => _$NoticesViewStateCopyWithImpl<NoticesViewState>(this as NoticesViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesViewState&&(identical(other.feed, _this.feed) || other.feed == _this.feed)&&(identical(other.selectedFilter, _this.selectedFilter) || other.selectedFilter == _this.selectedFilter)&&(identical(other.isMarkingAllRead, _this.isMarkingAllRead) || other.isMarkingAllRead == _this.isMarkingAllRead)&&(identical(other.hasPendingReadSaves, _this.hasPendingReadSaves) || other.hasPendingReadSaves == _this.hasPendingReadSaves));
}


@override
int get hashCode {
  final _this = this as NoticesViewState;
  return Object.hash(runtimeType,_this.feed,_this.selectedFilter,_this.isMarkingAllRead,_this.hasPendingReadSaves);
}

@override
String toString() {
  final _this = this as NoticesViewState;
  return 'NoticesViewState(feed: ${_this.feed}, selectedFilter: ${_this.selectedFilter}, isMarkingAllRead: ${_this.isMarkingAllRead}, hasPendingReadSaves: ${_this.hasPendingReadSaves})';
}


}

/// @nodoc
abstract mixin class $NoticesViewStateCopyWith<$Res>  {
  factory $NoticesViewStateCopyWith(NoticesViewState value, $Res Function(NoticesViewState) _then) = _$NoticesViewStateCopyWithImpl;
@useResult
$Res call({
 NoticesFeed feed, NoticeFilter selectedFilter, bool isMarkingAllRead, bool hasPendingReadSaves
});


$NoticesFeedCopyWith<$Res> get feed;

}
/// @nodoc
class _$NoticesViewStateCopyWithImpl<$Res>
    implements $NoticesViewStateCopyWith<$Res> {
  _$NoticesViewStateCopyWithImpl(this._self, this._then);

  final NoticesViewState _self;
  final $Res Function(NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? feed = null,Object? selectedFilter = null,Object? isMarkingAllRead = null,Object? hasPendingReadSaves = null,}) {
  return _then(NoticesViewState(
feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as NoticesFeed,selectedFilter: null == selectedFilter ? _self.selectedFilter : selectedFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,hasPendingReadSaves: null == hasPendingReadSaves ? _self.hasPendingReadSaves : hasPendingReadSaves // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticesFeedCopyWith<$Res> get feed {
  
  return $NoticesFeedCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoticesViewState].
extension NoticesViewStatePatterns on NoticesViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesViewState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesViewState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticesFeed feed,  NoticeFilter selectedFilter,  bool isMarkingAllRead,  bool hasPendingReadSaves)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.feed,_that.selectedFilter,_that.isMarkingAllRead,_that.hasPendingReadSaves);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticesFeed feed,  NoticeFilter selectedFilter,  bool isMarkingAllRead,  bool hasPendingReadSaves)  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState():
return $default(_that.feed,_that.selectedFilter,_that.isMarkingAllRead,_that.hasPendingReadSaves);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticesFeed feed,  NoticeFilter selectedFilter,  bool isMarkingAllRead,  bool hasPendingReadSaves)?  $default,) {final _that = this;
switch (_that) {
case _NoticesViewState() when $default != null:
return $default(_that.feed,_that.selectedFilter,_that.isMarkingAllRead,_that.hasPendingReadSaves);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesViewState implements NoticesViewState {
  const _NoticesViewState({required this.feed, this.selectedFilter = NoticeFilter.all, this.isMarkingAllRead = false, this.hasPendingReadSaves = false});
  

@override final  NoticesFeed feed;
@override@JsonKey() final  NoticeFilter selectedFilter;
@override@JsonKey() final  bool isMarkingAllRead;
@override@JsonKey() final  bool hasPendingReadSaves;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesViewStateCopyWith<_NoticesViewState> get copyWith => __$NoticesViewStateCopyWithImpl<_NoticesViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesViewState&&(identical(other.feed, feed) || other.feed == feed)&&(identical(other.selectedFilter, selectedFilter) || other.selectedFilter == selectedFilter)&&(identical(other.isMarkingAllRead, isMarkingAllRead) || other.isMarkingAllRead == isMarkingAllRead)&&(identical(other.hasPendingReadSaves, hasPendingReadSaves) || other.hasPendingReadSaves == hasPendingReadSaves));
}


@override
int get hashCode {
    return Object.hash(runtimeType,feed,selectedFilter,isMarkingAllRead,hasPendingReadSaves);
}

@override
String toString() {
    return 'NoticesViewState(feed: $feed, selectedFilter: $selectedFilter, isMarkingAllRead: $isMarkingAllRead, hasPendingReadSaves: $hasPendingReadSaves)';
}


}

/// @nodoc
abstract mixin class _$NoticesViewStateCopyWith<$Res> implements $NoticesViewStateCopyWith<$Res> {
  factory _$NoticesViewStateCopyWith(_NoticesViewState value, $Res Function(_NoticesViewState) _then) = __$NoticesViewStateCopyWithImpl;
@override @useResult
$Res call({
 NoticesFeed feed, NoticeFilter selectedFilter, bool isMarkingAllRead, bool hasPendingReadSaves
});


@override $NoticesFeedCopyWith<$Res> get feed;

}
/// @nodoc
class __$NoticesViewStateCopyWithImpl<$Res>
    implements _$NoticesViewStateCopyWith<$Res> {
  __$NoticesViewStateCopyWithImpl(this._self, this._then);

  final _NoticesViewState _self;
  final $Res Function(_NoticesViewState) _then;

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? feed = null,Object? selectedFilter = null,Object? isMarkingAllRead = null,Object? hasPendingReadSaves = null,}) {
  return _then(_NoticesViewState(
feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as NoticesFeed,selectedFilter: null == selectedFilter ? _self.selectedFilter : selectedFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,isMarkingAllRead: null == isMarkingAllRead ? _self.isMarkingAllRead : isMarkingAllRead // ignore: cast_nullable_to_non_nullable
as bool,hasPendingReadSaves: null == hasPendingReadSaves ? _self.hasPendingReadSaves : hasPendingReadSaves // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of NoticesViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoticesFeedCopyWith<$Res> get feed {
  
  return $NoticesFeedCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}
}

// dart format on
