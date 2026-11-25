// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CallState {

 List<CallModel> get incomingCalls; CallModel? get currentCall; String? get createdCallId; bool get isLoading; String? get errorMessage;
/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallStateCopyWith<CallState> get copyWith => _$CallStateCopyWithImpl<CallState>(this as CallState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CallState&&const DeepCollectionEquality().equals(other.incomingCalls, incomingCalls)&&(identical(other.currentCall, currentCall) || other.currentCall == currentCall)&&(identical(other.createdCallId, createdCallId) || other.createdCallId == createdCallId)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(incomingCalls),currentCall,createdCallId,isLoading,errorMessage);

@override
String toString() {
  return 'CallState(incomingCalls: $incomingCalls, currentCall: $currentCall, createdCallId: $createdCallId, isLoading: $isLoading, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $CallStateCopyWith<$Res>  {
  factory $CallStateCopyWith(CallState value, $Res Function(CallState) _then) = _$CallStateCopyWithImpl;
@useResult
$Res call({
 List<CallModel> incomingCalls, CallModel? currentCall, String? createdCallId, bool isLoading, String? errorMessage
});




}
/// @nodoc
class _$CallStateCopyWithImpl<$Res>
    implements $CallStateCopyWith<$Res> {
  _$CallStateCopyWithImpl(this._self, this._then);

  final CallState _self;
  final $Res Function(CallState) _then;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? incomingCalls = null,Object? currentCall = freezed,Object? createdCallId = freezed,Object? isLoading = null,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
incomingCalls: null == incomingCalls ? _self.incomingCalls : incomingCalls // ignore: cast_nullable_to_non_nullable
as List<CallModel>,currentCall: freezed == currentCall ? _self.currentCall : currentCall // ignore: cast_nullable_to_non_nullable
as CallModel?,createdCallId: freezed == createdCallId ? _self.createdCallId : createdCallId // ignore: cast_nullable_to_non_nullable
as String?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CallState].
extension CallStatePatterns on CallState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CallState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CallState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CallState value)  $default,){
final _that = this;
switch (_that) {
case _CallState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CallState value)?  $default,){
final _that = this;
switch (_that) {
case _CallState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CallModel> incomingCalls,  CallModel? currentCall,  String? createdCallId,  bool isLoading,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.incomingCalls,_that.currentCall,_that.createdCallId,_that.isLoading,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CallModel> incomingCalls,  CallModel? currentCall,  String? createdCallId,  bool isLoading,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _CallState():
return $default(_that.incomingCalls,_that.currentCall,_that.createdCallId,_that.isLoading,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CallModel> incomingCalls,  CallModel? currentCall,  String? createdCallId,  bool isLoading,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _CallState() when $default != null:
return $default(_that.incomingCalls,_that.currentCall,_that.createdCallId,_that.isLoading,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _CallState implements CallState {
  const _CallState({final  List<CallModel> incomingCalls = const [], this.currentCall, this.createdCallId, this.isLoading = false, this.errorMessage}): _incomingCalls = incomingCalls;
  

 final  List<CallModel> _incomingCalls;
@override@JsonKey() List<CallModel> get incomingCalls {
  if (_incomingCalls is EqualUnmodifiableListView) return _incomingCalls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_incomingCalls);
}

@override final  CallModel? currentCall;
@override final  String? createdCallId;
@override@JsonKey() final  bool isLoading;
@override final  String? errorMessage;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CallStateCopyWith<_CallState> get copyWith => __$CallStateCopyWithImpl<_CallState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CallState&&const DeepCollectionEquality().equals(other._incomingCalls, _incomingCalls)&&(identical(other.currentCall, currentCall) || other.currentCall == currentCall)&&(identical(other.createdCallId, createdCallId) || other.createdCallId == createdCallId)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_incomingCalls),currentCall,createdCallId,isLoading,errorMessage);

@override
String toString() {
  return 'CallState(incomingCalls: $incomingCalls, currentCall: $currentCall, createdCallId: $createdCallId, isLoading: $isLoading, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$CallStateCopyWith<$Res> implements $CallStateCopyWith<$Res> {
  factory _$CallStateCopyWith(_CallState value, $Res Function(_CallState) _then) = __$CallStateCopyWithImpl;
@override @useResult
$Res call({
 List<CallModel> incomingCalls, CallModel? currentCall, String? createdCallId, bool isLoading, String? errorMessage
});




}
/// @nodoc
class __$CallStateCopyWithImpl<$Res>
    implements _$CallStateCopyWith<$Res> {
  __$CallStateCopyWithImpl(this._self, this._then);

  final _CallState _self;
  final $Res Function(_CallState) _then;

/// Create a copy of CallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? incomingCalls = null,Object? currentCall = freezed,Object? createdCallId = freezed,Object? isLoading = null,Object? errorMessage = freezed,}) {
  return _then(_CallState(
incomingCalls: null == incomingCalls ? _self._incomingCalls : incomingCalls // ignore: cast_nullable_to_non_nullable
as List<CallModel>,currentCall: freezed == currentCall ? _self.currentCall : currentCall // ignore: cast_nullable_to_non_nullable
as CallModel?,createdCallId: freezed == createdCallId ? _self.createdCallId : createdCallId // ignore: cast_nullable_to_non_nullable
as String?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
