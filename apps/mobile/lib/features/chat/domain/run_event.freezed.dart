// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
RunEvent _$RunEventFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'status':
          return StatusRunEvent.fromJson(
            json
          );
                case 'message':
          return MessageRunEvent.fromJson(
            json
          );
                case 'thinking':
          return ThinkingRunEvent.fromJson(
            json
          );
                case 'tool_call':
          return ToolCallRunEvent.fromJson(
            json
          );
                case 'file_diff':
          return FileDiffRunEvent.fromJson(
            json
          );
                case 'plan':
          return PlanRunEvent.fromJson(
            json
          );
                case 'pull_request':
          return PullRequestRunEvent.fromJson(
            json
          );
                case 'usage':
          return UsageRunEvent.fromJson(
            json
          );
                case 'error':
          return ErrorRunEvent.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'RunEvent',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$RunEvent {



  /// Serializes this RunEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunEvent);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RunEvent()';
}


}

/// @nodoc
class $RunEventCopyWith<$Res>  {
$RunEventCopyWith(RunEvent _, $Res Function(RunEvent) __);
}


/// Adds pattern-matching-related methods to [RunEvent].
extension RunEventPatterns on RunEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StatusRunEvent value)?  status,TResult Function( MessageRunEvent value)?  message,TResult Function( ThinkingRunEvent value)?  thinking,TResult Function( ToolCallRunEvent value)?  toolCall,TResult Function( FileDiffRunEvent value)?  fileDiff,TResult Function( PlanRunEvent value)?  plan,TResult Function( PullRequestRunEvent value)?  pullRequest,TResult Function( UsageRunEvent value)?  usage,TResult Function( ErrorRunEvent value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StatusRunEvent() when status != null:
return status(_that);case MessageRunEvent() when message != null:
return message(_that);case ThinkingRunEvent() when thinking != null:
return thinking(_that);case ToolCallRunEvent() when toolCall != null:
return toolCall(_that);case FileDiffRunEvent() when fileDiff != null:
return fileDiff(_that);case PlanRunEvent() when plan != null:
return plan(_that);case PullRequestRunEvent() when pullRequest != null:
return pullRequest(_that);case UsageRunEvent() when usage != null:
return usage(_that);case ErrorRunEvent() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StatusRunEvent value)  status,required TResult Function( MessageRunEvent value)  message,required TResult Function( ThinkingRunEvent value)  thinking,required TResult Function( ToolCallRunEvent value)  toolCall,required TResult Function( FileDiffRunEvent value)  fileDiff,required TResult Function( PlanRunEvent value)  plan,required TResult Function( PullRequestRunEvent value)  pullRequest,required TResult Function( UsageRunEvent value)  usage,required TResult Function( ErrorRunEvent value)  error,}){
final _that = this;
switch (_that) {
case StatusRunEvent():
return status(_that);case MessageRunEvent():
return message(_that);case ThinkingRunEvent():
return thinking(_that);case ToolCallRunEvent():
return toolCall(_that);case FileDiffRunEvent():
return fileDiff(_that);case PlanRunEvent():
return plan(_that);case PullRequestRunEvent():
return pullRequest(_that);case UsageRunEvent():
return usage(_that);case ErrorRunEvent():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StatusRunEvent value)?  status,TResult? Function( MessageRunEvent value)?  message,TResult? Function( ThinkingRunEvent value)?  thinking,TResult? Function( ToolCallRunEvent value)?  toolCall,TResult? Function( FileDiffRunEvent value)?  fileDiff,TResult? Function( PlanRunEvent value)?  plan,TResult? Function( PullRequestRunEvent value)?  pullRequest,TResult? Function( UsageRunEvent value)?  usage,TResult? Function( ErrorRunEvent value)?  error,}){
final _that = this;
switch (_that) {
case StatusRunEvent() when status != null:
return status(_that);case MessageRunEvent() when message != null:
return message(_that);case ThinkingRunEvent() when thinking != null:
return thinking(_that);case ToolCallRunEvent() when toolCall != null:
return toolCall(_that);case FileDiffRunEvent() when fileDiff != null:
return fileDiff(_that);case PlanRunEvent() when plan != null:
return plan(_that);case PullRequestRunEvent() when pullRequest != null:
return pullRequest(_that);case UsageRunEvent() when usage != null:
return usage(_that);case ErrorRunEvent() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String state,  String? mode)?  status,TResult Function( String role,  String deltaText)?  message,TResult Function( String? deltaText,  bool? completed,  int? durationMs)?  thinking,TResult Function( String name,  String summary,  String? callId,  String? status)?  toolCall,TResult Function( String path,  String patch)?  fileDiff,TResult Function( String markdown)?  plan,TResult Function( int number,  String url,  String branch)?  pullRequest,TResult Function( int? tokensIn,  int? tokensOut,  int? cacheReadTokens,  int? cacheWriteTokens)?  usage,TResult Function( String code,  String message,  bool retryable,  String? provider,  String? helpUrl)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StatusRunEvent() when status != null:
return status(_that.state,_that.mode);case MessageRunEvent() when message != null:
return message(_that.role,_that.deltaText);case ThinkingRunEvent() when thinking != null:
return thinking(_that.deltaText,_that.completed,_that.durationMs);case ToolCallRunEvent() when toolCall != null:
return toolCall(_that.name,_that.summary,_that.callId,_that.status);case FileDiffRunEvent() when fileDiff != null:
return fileDiff(_that.path,_that.patch);case PlanRunEvent() when plan != null:
return plan(_that.markdown);case PullRequestRunEvent() when pullRequest != null:
return pullRequest(_that.number,_that.url,_that.branch);case UsageRunEvent() when usage != null:
return usage(_that.tokensIn,_that.tokensOut,_that.cacheReadTokens,_that.cacheWriteTokens);case ErrorRunEvent() when error != null:
return error(_that.code,_that.message,_that.retryable,_that.provider,_that.helpUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String state,  String? mode)  status,required TResult Function( String role,  String deltaText)  message,required TResult Function( String? deltaText,  bool? completed,  int? durationMs)  thinking,required TResult Function( String name,  String summary,  String? callId,  String? status)  toolCall,required TResult Function( String path,  String patch)  fileDiff,required TResult Function( String markdown)  plan,required TResult Function( int number,  String url,  String branch)  pullRequest,required TResult Function( int? tokensIn,  int? tokensOut,  int? cacheReadTokens,  int? cacheWriteTokens)  usage,required TResult Function( String code,  String message,  bool retryable,  String? provider,  String? helpUrl)  error,}) {final _that = this;
switch (_that) {
case StatusRunEvent():
return status(_that.state,_that.mode);case MessageRunEvent():
return message(_that.role,_that.deltaText);case ThinkingRunEvent():
return thinking(_that.deltaText,_that.completed,_that.durationMs);case ToolCallRunEvent():
return toolCall(_that.name,_that.summary,_that.callId,_that.status);case FileDiffRunEvent():
return fileDiff(_that.path,_that.patch);case PlanRunEvent():
return plan(_that.markdown);case PullRequestRunEvent():
return pullRequest(_that.number,_that.url,_that.branch);case UsageRunEvent():
return usage(_that.tokensIn,_that.tokensOut,_that.cacheReadTokens,_that.cacheWriteTokens);case ErrorRunEvent():
return error(_that.code,_that.message,_that.retryable,_that.provider,_that.helpUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String state,  String? mode)?  status,TResult? Function( String role,  String deltaText)?  message,TResult? Function( String? deltaText,  bool? completed,  int? durationMs)?  thinking,TResult? Function( String name,  String summary,  String? callId,  String? status)?  toolCall,TResult? Function( String path,  String patch)?  fileDiff,TResult? Function( String markdown)?  plan,TResult? Function( int number,  String url,  String branch)?  pullRequest,TResult? Function( int? tokensIn,  int? tokensOut,  int? cacheReadTokens,  int? cacheWriteTokens)?  usage,TResult? Function( String code,  String message,  bool retryable,  String? provider,  String? helpUrl)?  error,}) {final _that = this;
switch (_that) {
case StatusRunEvent() when status != null:
return status(_that.state,_that.mode);case MessageRunEvent() when message != null:
return message(_that.role,_that.deltaText);case ThinkingRunEvent() when thinking != null:
return thinking(_that.deltaText,_that.completed,_that.durationMs);case ToolCallRunEvent() when toolCall != null:
return toolCall(_that.name,_that.summary,_that.callId,_that.status);case FileDiffRunEvent() when fileDiff != null:
return fileDiff(_that.path,_that.patch);case PlanRunEvent() when plan != null:
return plan(_that.markdown);case PullRequestRunEvent() when pullRequest != null:
return pullRequest(_that.number,_that.url,_that.branch);case UsageRunEvent() when usage != null:
return usage(_that.tokensIn,_that.tokensOut,_that.cacheReadTokens,_that.cacheWriteTokens);case ErrorRunEvent() when error != null:
return error(_that.code,_that.message,_that.retryable,_that.provider,_that.helpUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class StatusRunEvent implements RunEvent {
  const StatusRunEvent({required this.state, this.mode, final  String? $type}): $type = $type ?? 'status';
  factory StatusRunEvent.fromJson(Map<String, dynamic> json) => _$StatusRunEventFromJson(json);

 final  String state;
 final  String? mode;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatusRunEventCopyWith<StatusRunEvent> get copyWith => _$StatusRunEventCopyWithImpl<StatusRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StatusRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatusRunEvent&&(identical(other.state, state) || other.state == state)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,state,mode);

@override
String toString() {
  return 'RunEvent.status(state: $state, mode: $mode)';
}


}

/// @nodoc
abstract mixin class $StatusRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $StatusRunEventCopyWith(StatusRunEvent value, $Res Function(StatusRunEvent) _then) = _$StatusRunEventCopyWithImpl;
@useResult
$Res call({
 String state, String? mode
});




}
/// @nodoc
class _$StatusRunEventCopyWithImpl<$Res>
    implements $StatusRunEventCopyWith<$Res> {
  _$StatusRunEventCopyWithImpl(this._self, this._then);

  final StatusRunEvent _self;
  final $Res Function(StatusRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? state = null,Object? mode = freezed,}) {
  return _then(StatusRunEvent(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MessageRunEvent implements RunEvent {
  const MessageRunEvent({required this.role, required this.deltaText, final  String? $type}): $type = $type ?? 'message';
  factory MessageRunEvent.fromJson(Map<String, dynamic> json) => _$MessageRunEventFromJson(json);

 final  String role;
 final  String deltaText;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessageRunEventCopyWith<MessageRunEvent> get copyWith => _$MessageRunEventCopyWithImpl<MessageRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessageRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessageRunEvent&&(identical(other.role, role) || other.role == role)&&(identical(other.deltaText, deltaText) || other.deltaText == deltaText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,role,deltaText);

@override
String toString() {
  return 'RunEvent.message(role: $role, deltaText: $deltaText)';
}


}

/// @nodoc
abstract mixin class $MessageRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $MessageRunEventCopyWith(MessageRunEvent value, $Res Function(MessageRunEvent) _then) = _$MessageRunEventCopyWithImpl;
@useResult
$Res call({
 String role, String deltaText
});




}
/// @nodoc
class _$MessageRunEventCopyWithImpl<$Res>
    implements $MessageRunEventCopyWith<$Res> {
  _$MessageRunEventCopyWithImpl(this._self, this._then);

  final MessageRunEvent _self;
  final $Res Function(MessageRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? role = null,Object? deltaText = null,}) {
  return _then(MessageRunEvent(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,deltaText: null == deltaText ? _self.deltaText : deltaText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ThinkingRunEvent implements RunEvent {
  const ThinkingRunEvent({this.deltaText, this.completed, this.durationMs, final  String? $type}): $type = $type ?? 'thinking';
  factory ThinkingRunEvent.fromJson(Map<String, dynamic> json) => _$ThinkingRunEventFromJson(json);

 final  String? deltaText;
 final  bool? completed;
 final  int? durationMs;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThinkingRunEventCopyWith<ThinkingRunEvent> get copyWith => _$ThinkingRunEventCopyWithImpl<ThinkingRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ThinkingRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThinkingRunEvent&&(identical(other.deltaText, deltaText) || other.deltaText == deltaText)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deltaText,completed,durationMs);

@override
String toString() {
  return 'RunEvent.thinking(deltaText: $deltaText, completed: $completed, durationMs: $durationMs)';
}


}

/// @nodoc
abstract mixin class $ThinkingRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $ThinkingRunEventCopyWith(ThinkingRunEvent value, $Res Function(ThinkingRunEvent) _then) = _$ThinkingRunEventCopyWithImpl;
@useResult
$Res call({
 String? deltaText, bool? completed, int? durationMs
});




}
/// @nodoc
class _$ThinkingRunEventCopyWithImpl<$Res>
    implements $ThinkingRunEventCopyWith<$Res> {
  _$ThinkingRunEventCopyWithImpl(this._self, this._then);

  final ThinkingRunEvent _self;
  final $Res Function(ThinkingRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? deltaText = freezed,Object? completed = freezed,Object? durationMs = freezed,}) {
  return _then(ThinkingRunEvent(
deltaText: freezed == deltaText ? _self.deltaText : deltaText // ignore: cast_nullable_to_non_nullable
as String?,completed: freezed == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool?,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ToolCallRunEvent implements RunEvent {
  const ToolCallRunEvent({required this.name, required this.summary, this.callId, this.status, final  String? $type}): $type = $type ?? 'tool_call';
  factory ToolCallRunEvent.fromJson(Map<String, dynamic> json) => _$ToolCallRunEventFromJson(json);

 final  String name;
 final  String summary;
 final  String? callId;
 final  String? status;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToolCallRunEventCopyWith<ToolCallRunEvent> get copyWith => _$ToolCallRunEventCopyWithImpl<ToolCallRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToolCallRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToolCallRunEvent&&(identical(other.name, name) || other.name == name)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,summary,callId,status);

@override
String toString() {
  return 'RunEvent.toolCall(name: $name, summary: $summary, callId: $callId, status: $status)';
}


}

/// @nodoc
abstract mixin class $ToolCallRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $ToolCallRunEventCopyWith(ToolCallRunEvent value, $Res Function(ToolCallRunEvent) _then) = _$ToolCallRunEventCopyWithImpl;
@useResult
$Res call({
 String name, String summary, String? callId, String? status
});




}
/// @nodoc
class _$ToolCallRunEventCopyWithImpl<$Res>
    implements $ToolCallRunEventCopyWith<$Res> {
  _$ToolCallRunEventCopyWithImpl(this._self, this._then);

  final ToolCallRunEvent _self;
  final $Res Function(ToolCallRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? summary = null,Object? callId = freezed,Object? status = freezed,}) {
  return _then(ToolCallRunEvent(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,callId: freezed == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class FileDiffRunEvent implements RunEvent {
  const FileDiffRunEvent({required this.path, required this.patch, final  String? $type}): $type = $type ?? 'file_diff';
  factory FileDiffRunEvent.fromJson(Map<String, dynamic> json) => _$FileDiffRunEventFromJson(json);

 final  String path;
 final  String patch;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileDiffRunEventCopyWith<FileDiffRunEvent> get copyWith => _$FileDiffRunEventCopyWithImpl<FileDiffRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FileDiffRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileDiffRunEvent&&(identical(other.path, path) || other.path == path)&&(identical(other.patch, patch) || other.patch == patch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,path,patch);

@override
String toString() {
  return 'RunEvent.fileDiff(path: $path, patch: $patch)';
}


}

/// @nodoc
abstract mixin class $FileDiffRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $FileDiffRunEventCopyWith(FileDiffRunEvent value, $Res Function(FileDiffRunEvent) _then) = _$FileDiffRunEventCopyWithImpl;
@useResult
$Res call({
 String path, String patch
});




}
/// @nodoc
class _$FileDiffRunEventCopyWithImpl<$Res>
    implements $FileDiffRunEventCopyWith<$Res> {
  _$FileDiffRunEventCopyWithImpl(this._self, this._then);

  final FileDiffRunEvent _self;
  final $Res Function(FileDiffRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? path = null,Object? patch = null,}) {
  return _then(FileDiffRunEvent(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,patch: null == patch ? _self.patch : patch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PlanRunEvent implements RunEvent {
  const PlanRunEvent({required this.markdown, final  String? $type}): $type = $type ?? 'plan';
  factory PlanRunEvent.fromJson(Map<String, dynamic> json) => _$PlanRunEventFromJson(json);

 final  String markdown;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanRunEventCopyWith<PlanRunEvent> get copyWith => _$PlanRunEventCopyWithImpl<PlanRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanRunEvent&&(identical(other.markdown, markdown) || other.markdown == markdown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,markdown);

@override
String toString() {
  return 'RunEvent.plan(markdown: $markdown)';
}


}

/// @nodoc
abstract mixin class $PlanRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $PlanRunEventCopyWith(PlanRunEvent value, $Res Function(PlanRunEvent) _then) = _$PlanRunEventCopyWithImpl;
@useResult
$Res call({
 String markdown
});




}
/// @nodoc
class _$PlanRunEventCopyWithImpl<$Res>
    implements $PlanRunEventCopyWith<$Res> {
  _$PlanRunEventCopyWithImpl(this._self, this._then);

  final PlanRunEvent _self;
  final $Res Function(PlanRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? markdown = null,}) {
  return _then(PlanRunEvent(
markdown: null == markdown ? _self.markdown : markdown // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PullRequestRunEvent implements RunEvent {
  const PullRequestRunEvent({required this.number, required this.url, required this.branch, final  String? $type}): $type = $type ?? 'pull_request';
  factory PullRequestRunEvent.fromJson(Map<String, dynamic> json) => _$PullRequestRunEventFromJson(json);

 final  int number;
 final  String url;
 final  String branch;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PullRequestRunEventCopyWith<PullRequestRunEvent> get copyWith => _$PullRequestRunEventCopyWithImpl<PullRequestRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PullRequestRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PullRequestRunEvent&&(identical(other.number, number) || other.number == number)&&(identical(other.url, url) || other.url == url)&&(identical(other.branch, branch) || other.branch == branch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,url,branch);

@override
String toString() {
  return 'RunEvent.pullRequest(number: $number, url: $url, branch: $branch)';
}


}

/// @nodoc
abstract mixin class $PullRequestRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $PullRequestRunEventCopyWith(PullRequestRunEvent value, $Res Function(PullRequestRunEvent) _then) = _$PullRequestRunEventCopyWithImpl;
@useResult
$Res call({
 int number, String url, String branch
});




}
/// @nodoc
class _$PullRequestRunEventCopyWithImpl<$Res>
    implements $PullRequestRunEventCopyWith<$Res> {
  _$PullRequestRunEventCopyWithImpl(this._self, this._then);

  final PullRequestRunEvent _self;
  final $Res Function(PullRequestRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? number = null,Object? url = null,Object? branch = null,}) {
  return _then(PullRequestRunEvent(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class UsageRunEvent implements RunEvent {
  const UsageRunEvent({this.tokensIn, this.tokensOut, this.cacheReadTokens, this.cacheWriteTokens, final  String? $type}): $type = $type ?? 'usage';
  factory UsageRunEvent.fromJson(Map<String, dynamic> json) => _$UsageRunEventFromJson(json);

 final  int? tokensIn;
 final  int? tokensOut;
 final  int? cacheReadTokens;
 final  int? cacheWriteTokens;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsageRunEventCopyWith<UsageRunEvent> get copyWith => _$UsageRunEventCopyWithImpl<UsageRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UsageRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UsageRunEvent&&(identical(other.tokensIn, tokensIn) || other.tokensIn == tokensIn)&&(identical(other.tokensOut, tokensOut) || other.tokensOut == tokensOut)&&(identical(other.cacheReadTokens, cacheReadTokens) || other.cacheReadTokens == cacheReadTokens)&&(identical(other.cacheWriteTokens, cacheWriteTokens) || other.cacheWriteTokens == cacheWriteTokens));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tokensIn,tokensOut,cacheReadTokens,cacheWriteTokens);

@override
String toString() {
  return 'RunEvent.usage(tokensIn: $tokensIn, tokensOut: $tokensOut, cacheReadTokens: $cacheReadTokens, cacheWriteTokens: $cacheWriteTokens)';
}


}

/// @nodoc
abstract mixin class $UsageRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $UsageRunEventCopyWith(UsageRunEvent value, $Res Function(UsageRunEvent) _then) = _$UsageRunEventCopyWithImpl;
@useResult
$Res call({
 int? tokensIn, int? tokensOut, int? cacheReadTokens, int? cacheWriteTokens
});




}
/// @nodoc
class _$UsageRunEventCopyWithImpl<$Res>
    implements $UsageRunEventCopyWith<$Res> {
  _$UsageRunEventCopyWithImpl(this._self, this._then);

  final UsageRunEvent _self;
  final $Res Function(UsageRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tokensIn = freezed,Object? tokensOut = freezed,Object? cacheReadTokens = freezed,Object? cacheWriteTokens = freezed,}) {
  return _then(UsageRunEvent(
tokensIn: freezed == tokensIn ? _self.tokensIn : tokensIn // ignore: cast_nullable_to_non_nullable
as int?,tokensOut: freezed == tokensOut ? _self.tokensOut : tokensOut // ignore: cast_nullable_to_non_nullable
as int?,cacheReadTokens: freezed == cacheReadTokens ? _self.cacheReadTokens : cacheReadTokens // ignore: cast_nullable_to_non_nullable
as int?,cacheWriteTokens: freezed == cacheWriteTokens ? _self.cacheWriteTokens : cacheWriteTokens // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ErrorRunEvent implements RunEvent {
  const ErrorRunEvent({required this.code, required this.message, required this.retryable, this.provider, this.helpUrl, final  String? $type}): $type = $type ?? 'error';
  factory ErrorRunEvent.fromJson(Map<String, dynamic> json) => _$ErrorRunEventFromJson(json);

 final  String code;
 final  String message;
 final  bool retryable;
 final  String? provider;
 final  String? helpUrl;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ErrorRunEventCopyWith<ErrorRunEvent> get copyWith => _$ErrorRunEventCopyWithImpl<ErrorRunEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ErrorRunEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ErrorRunEvent&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&(identical(other.retryable, retryable) || other.retryable == retryable)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.helpUrl, helpUrl) || other.helpUrl == helpUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message,retryable,provider,helpUrl);

@override
String toString() {
  return 'RunEvent.error(code: $code, message: $message, retryable: $retryable, provider: $provider, helpUrl: $helpUrl)';
}


}

/// @nodoc
abstract mixin class $ErrorRunEventCopyWith<$Res> implements $RunEventCopyWith<$Res> {
  factory $ErrorRunEventCopyWith(ErrorRunEvent value, $Res Function(ErrorRunEvent) _then) = _$ErrorRunEventCopyWithImpl;
@useResult
$Res call({
 String code, String message, bool retryable, String? provider, String? helpUrl
});




}
/// @nodoc
class _$ErrorRunEventCopyWithImpl<$Res>
    implements $ErrorRunEventCopyWith<$Res> {
  _$ErrorRunEventCopyWithImpl(this._self, this._then);

  final ErrorRunEvent _self;
  final $Res Function(ErrorRunEvent) _then;

/// Create a copy of RunEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,Object? retryable = null,Object? provider = freezed,Object? helpUrl = freezed,}) {
  return _then(ErrorRunEvent(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,retryable: null == retryable ? _self.retryable : retryable // ignore: cast_nullable_to_non_nullable
as bool,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,helpUrl: freezed == helpUrl ? _self.helpUrl : helpUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RunEventEnvelope {

 int get seq; RunEvent get event;
/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunEventEnvelopeCopyWith<RunEventEnvelope> get copyWith => _$RunEventEnvelopeCopyWithImpl<RunEventEnvelope>(this as RunEventEnvelope, _$identity);

  /// Serializes this RunEventEnvelope to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunEventEnvelope&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.event, event) || other.event == event));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,event);

@override
String toString() {
  return 'RunEventEnvelope(seq: $seq, event: $event)';
}


}

/// @nodoc
abstract mixin class $RunEventEnvelopeCopyWith<$Res>  {
  factory $RunEventEnvelopeCopyWith(RunEventEnvelope value, $Res Function(RunEventEnvelope) _then) = _$RunEventEnvelopeCopyWithImpl;
@useResult
$Res call({
 int seq, RunEvent event
});


$RunEventCopyWith<$Res> get event;

}
/// @nodoc
class _$RunEventEnvelopeCopyWithImpl<$Res>
    implements $RunEventEnvelopeCopyWith<$Res> {
  _$RunEventEnvelopeCopyWithImpl(this._self, this._then);

  final RunEventEnvelope _self;
  final $Res Function(RunEventEnvelope) _then;

/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seq = null,Object? event = null,}) {
  return _then(_self.copyWith(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as RunEvent,
  ));
}
/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunEventCopyWith<$Res> get event {
  
  return $RunEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// Adds pattern-matching-related methods to [RunEventEnvelope].
extension RunEventEnvelopePatterns on RunEventEnvelope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunEventEnvelope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunEventEnvelope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunEventEnvelope value)  $default,){
final _that = this;
switch (_that) {
case _RunEventEnvelope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunEventEnvelope value)?  $default,){
final _that = this;
switch (_that) {
case _RunEventEnvelope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int seq,  RunEvent event)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunEventEnvelope() when $default != null:
return $default(_that.seq,_that.event);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int seq,  RunEvent event)  $default,) {final _that = this;
switch (_that) {
case _RunEventEnvelope():
return $default(_that.seq,_that.event);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int seq,  RunEvent event)?  $default,) {final _that = this;
switch (_that) {
case _RunEventEnvelope() when $default != null:
return $default(_that.seq,_that.event);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RunEventEnvelope implements RunEventEnvelope {
  const _RunEventEnvelope({required this.seq, required this.event});
  factory _RunEventEnvelope.fromJson(Map<String, dynamic> json) => _$RunEventEnvelopeFromJson(json);

@override final  int seq;
@override final  RunEvent event;

/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunEventEnvelopeCopyWith<_RunEventEnvelope> get copyWith => __$RunEventEnvelopeCopyWithImpl<_RunEventEnvelope>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RunEventEnvelopeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunEventEnvelope&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.event, event) || other.event == event));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,event);

@override
String toString() {
  return 'RunEventEnvelope(seq: $seq, event: $event)';
}


}

/// @nodoc
abstract mixin class _$RunEventEnvelopeCopyWith<$Res> implements $RunEventEnvelopeCopyWith<$Res> {
  factory _$RunEventEnvelopeCopyWith(_RunEventEnvelope value, $Res Function(_RunEventEnvelope) _then) = __$RunEventEnvelopeCopyWithImpl;
@override @useResult
$Res call({
 int seq, RunEvent event
});


@override $RunEventCopyWith<$Res> get event;

}
/// @nodoc
class __$RunEventEnvelopeCopyWithImpl<$Res>
    implements _$RunEventEnvelopeCopyWith<$Res> {
  __$RunEventEnvelopeCopyWithImpl(this._self, this._then);

  final _RunEventEnvelope _self;
  final $Res Function(_RunEventEnvelope) _then;

/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seq = null,Object? event = null,}) {
  return _then(_RunEventEnvelope(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as RunEvent,
  ));
}

/// Create a copy of RunEventEnvelope
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunEventCopyWith<$Res> get event {
  
  return $RunEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// @nodoc
mixin _$Agent {

 String get id; String get title; String get repoUrl; String get baseBranch; String get defaultModel; String get defaultMode; DateTime get createdAt; List<ModelParameterValue> get defaultParams; String? get cursorAgentId; DateTime? get archivedAt;
/// Create a copy of Agent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentCopyWith<Agent> get copyWith => _$AgentCopyWithImpl<Agent>(this as Agent, _$identity);

  /// Serializes this Agent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Agent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.repoUrl, repoUrl) || other.repoUrl == repoUrl)&&(identical(other.baseBranch, baseBranch) || other.baseBranch == baseBranch)&&(identical(other.defaultModel, defaultModel) || other.defaultModel == defaultModel)&&(identical(other.defaultMode, defaultMode) || other.defaultMode == defaultMode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.defaultParams, defaultParams)&&(identical(other.cursorAgentId, cursorAgentId) || other.cursorAgentId == cursorAgentId)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,repoUrl,baseBranch,defaultModel,defaultMode,createdAt,const DeepCollectionEquality().hash(defaultParams),cursorAgentId,archivedAt);

@override
String toString() {
  return 'Agent(id: $id, title: $title, repoUrl: $repoUrl, baseBranch: $baseBranch, defaultModel: $defaultModel, defaultMode: $defaultMode, createdAt: $createdAt, defaultParams: $defaultParams, cursorAgentId: $cursorAgentId, archivedAt: $archivedAt)';
}


}

/// @nodoc
abstract mixin class $AgentCopyWith<$Res>  {
  factory $AgentCopyWith(Agent value, $Res Function(Agent) _then) = _$AgentCopyWithImpl;
@useResult
$Res call({
 String id, String title, String repoUrl, String baseBranch, String defaultModel, String defaultMode, DateTime createdAt, List<ModelParameterValue> defaultParams, String? cursorAgentId, DateTime? archivedAt
});




}
/// @nodoc
class _$AgentCopyWithImpl<$Res>
    implements $AgentCopyWith<$Res> {
  _$AgentCopyWithImpl(this._self, this._then);

  final Agent _self;
  final $Res Function(Agent) _then;

/// Create a copy of Agent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? repoUrl = null,Object? baseBranch = null,Object? defaultModel = null,Object? defaultMode = null,Object? createdAt = null,Object? defaultParams = null,Object? cursorAgentId = freezed,Object? archivedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,repoUrl: null == repoUrl ? _self.repoUrl : repoUrl // ignore: cast_nullable_to_non_nullable
as String,baseBranch: null == baseBranch ? _self.baseBranch : baseBranch // ignore: cast_nullable_to_non_nullable
as String,defaultModel: null == defaultModel ? _self.defaultModel : defaultModel // ignore: cast_nullable_to_non_nullable
as String,defaultMode: null == defaultMode ? _self.defaultMode : defaultMode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,defaultParams: null == defaultParams ? _self.defaultParams : defaultParams // ignore: cast_nullable_to_non_nullable
as List<ModelParameterValue>,cursorAgentId: freezed == cursorAgentId ? _self.cursorAgentId : cursorAgentId // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Agent].
extension AgentPatterns on Agent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Agent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Agent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Agent value)  $default,){
final _that = this;
switch (_that) {
case _Agent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Agent value)?  $default,){
final _that = this;
switch (_that) {
case _Agent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String repoUrl,  String baseBranch,  String defaultModel,  String defaultMode,  DateTime createdAt,  List<ModelParameterValue> defaultParams,  String? cursorAgentId,  DateTime? archivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Agent() when $default != null:
return $default(_that.id,_that.title,_that.repoUrl,_that.baseBranch,_that.defaultModel,_that.defaultMode,_that.createdAt,_that.defaultParams,_that.cursorAgentId,_that.archivedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String repoUrl,  String baseBranch,  String defaultModel,  String defaultMode,  DateTime createdAt,  List<ModelParameterValue> defaultParams,  String? cursorAgentId,  DateTime? archivedAt)  $default,) {final _that = this;
switch (_that) {
case _Agent():
return $default(_that.id,_that.title,_that.repoUrl,_that.baseBranch,_that.defaultModel,_that.defaultMode,_that.createdAt,_that.defaultParams,_that.cursorAgentId,_that.archivedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String repoUrl,  String baseBranch,  String defaultModel,  String defaultMode,  DateTime createdAt,  List<ModelParameterValue> defaultParams,  String? cursorAgentId,  DateTime? archivedAt)?  $default,) {final _that = this;
switch (_that) {
case _Agent() when $default != null:
return $default(_that.id,_that.title,_that.repoUrl,_that.baseBranch,_that.defaultModel,_that.defaultMode,_that.createdAt,_that.defaultParams,_that.cursorAgentId,_that.archivedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Agent implements Agent {
  const _Agent({required this.id, required this.title, required this.repoUrl, required this.baseBranch, required this.defaultModel, required this.defaultMode, required this.createdAt, final  List<ModelParameterValue> defaultParams = const [], this.cursorAgentId, this.archivedAt}): _defaultParams = defaultParams;
  factory _Agent.fromJson(Map<String, dynamic> json) => _$AgentFromJson(json);

@override final  String id;
@override final  String title;
@override final  String repoUrl;
@override final  String baseBranch;
@override final  String defaultModel;
@override final  String defaultMode;
@override final  DateTime createdAt;
 final  List<ModelParameterValue> _defaultParams;
@override@JsonKey() List<ModelParameterValue> get defaultParams {
  if (_defaultParams is EqualUnmodifiableListView) return _defaultParams;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_defaultParams);
}

@override final  String? cursorAgentId;
@override final  DateTime? archivedAt;

/// Create a copy of Agent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentCopyWith<_Agent> get copyWith => __$AgentCopyWithImpl<_Agent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Agent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.repoUrl, repoUrl) || other.repoUrl == repoUrl)&&(identical(other.baseBranch, baseBranch) || other.baseBranch == baseBranch)&&(identical(other.defaultModel, defaultModel) || other.defaultModel == defaultModel)&&(identical(other.defaultMode, defaultMode) || other.defaultMode == defaultMode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other._defaultParams, _defaultParams)&&(identical(other.cursorAgentId, cursorAgentId) || other.cursorAgentId == cursorAgentId)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,repoUrl,baseBranch,defaultModel,defaultMode,createdAt,const DeepCollectionEquality().hash(_defaultParams),cursorAgentId,archivedAt);

@override
String toString() {
  return 'Agent(id: $id, title: $title, repoUrl: $repoUrl, baseBranch: $baseBranch, defaultModel: $defaultModel, defaultMode: $defaultMode, createdAt: $createdAt, defaultParams: $defaultParams, cursorAgentId: $cursorAgentId, archivedAt: $archivedAt)';
}


}

/// @nodoc
abstract mixin class _$AgentCopyWith<$Res> implements $AgentCopyWith<$Res> {
  factory _$AgentCopyWith(_Agent value, $Res Function(_Agent) _then) = __$AgentCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String repoUrl, String baseBranch, String defaultModel, String defaultMode, DateTime createdAt, List<ModelParameterValue> defaultParams, String? cursorAgentId, DateTime? archivedAt
});




}
/// @nodoc
class __$AgentCopyWithImpl<$Res>
    implements _$AgentCopyWith<$Res> {
  __$AgentCopyWithImpl(this._self, this._then);

  final _Agent _self;
  final $Res Function(_Agent) _then;

/// Create a copy of Agent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? repoUrl = null,Object? baseBranch = null,Object? defaultModel = null,Object? defaultMode = null,Object? createdAt = null,Object? defaultParams = null,Object? cursorAgentId = freezed,Object? archivedAt = freezed,}) {
  return _then(_Agent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,repoUrl: null == repoUrl ? _self.repoUrl : repoUrl // ignore: cast_nullable_to_non_nullable
as String,baseBranch: null == baseBranch ? _self.baseBranch : baseBranch // ignore: cast_nullable_to_non_nullable
as String,defaultModel: null == defaultModel ? _self.defaultModel : defaultModel // ignore: cast_nullable_to_non_nullable
as String,defaultMode: null == defaultMode ? _self.defaultMode : defaultMode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,defaultParams: null == defaultParams ? _self._defaultParams : defaultParams // ignore: cast_nullable_to_non_nullable
as List<ModelParameterValue>,cursorAgentId: freezed == cursorAgentId ? _self.cursorAgentId : cursorAgentId // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ModelParameterValue {

 String get value; String? get id; String? get displayName;
/// Create a copy of ModelParameterValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelParameterValueCopyWith<ModelParameterValue> get copyWith => _$ModelParameterValueCopyWithImpl<ModelParameterValue>(this as ModelParameterValue, _$identity);

  /// Serializes this ModelParameterValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelParameterValue&&(identical(other.value, value) || other.value == value)&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,value,id,displayName);

@override
String toString() {
  return 'ModelParameterValue(value: $value, id: $id, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class $ModelParameterValueCopyWith<$Res>  {
  factory $ModelParameterValueCopyWith(ModelParameterValue value, $Res Function(ModelParameterValue) _then) = _$ModelParameterValueCopyWithImpl;
@useResult
$Res call({
 String value, String? id, String? displayName
});




}
/// @nodoc
class _$ModelParameterValueCopyWithImpl<$Res>
    implements $ModelParameterValueCopyWith<$Res> {
  _$ModelParameterValueCopyWithImpl(this._self, this._then);

  final ModelParameterValue _self;
  final $Res Function(ModelParameterValue) _then;

/// Create a copy of ModelParameterValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? id = freezed,Object? displayName = freezed,}) {
  return _then(_self.copyWith(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelParameterValue].
extension ModelParameterValuePatterns on ModelParameterValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelParameterValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelParameterValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelParameterValue value)  $default,){
final _that = this;
switch (_that) {
case _ModelParameterValue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelParameterValue value)?  $default,){
final _that = this;
switch (_that) {
case _ModelParameterValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  String? id,  String? displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelParameterValue() when $default != null:
return $default(_that.value,_that.id,_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  String? id,  String? displayName)  $default,) {final _that = this;
switch (_that) {
case _ModelParameterValue():
return $default(_that.value,_that.id,_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  String? id,  String? displayName)?  $default,) {final _that = this;
switch (_that) {
case _ModelParameterValue() when $default != null:
return $default(_that.value,_that.id,_that.displayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelParameterValue implements ModelParameterValue {
  const _ModelParameterValue({required this.value, this.id, this.displayName});
  factory _ModelParameterValue.fromJson(Map<String, dynamic> json) => _$ModelParameterValueFromJson(json);

@override final  String value;
@override final  String? id;
@override final  String? displayName;

/// Create a copy of ModelParameterValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelParameterValueCopyWith<_ModelParameterValue> get copyWith => __$ModelParameterValueCopyWithImpl<_ModelParameterValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelParameterValueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelParameterValue&&(identical(other.value, value) || other.value == value)&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,value,id,displayName);

@override
String toString() {
  return 'ModelParameterValue(value: $value, id: $id, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$ModelParameterValueCopyWith<$Res> implements $ModelParameterValueCopyWith<$Res> {
  factory _$ModelParameterValueCopyWith(_ModelParameterValue value, $Res Function(_ModelParameterValue) _then) = __$ModelParameterValueCopyWithImpl;
@override @useResult
$Res call({
 String value, String? id, String? displayName
});




}
/// @nodoc
class __$ModelParameterValueCopyWithImpl<$Res>
    implements _$ModelParameterValueCopyWith<$Res> {
  __$ModelParameterValueCopyWithImpl(this._self, this._then);

  final _ModelParameterValue _self;
  final $Res Function(_ModelParameterValue) _then;

/// Create a copy of ModelParameterValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? id = freezed,Object? displayName = freezed,}) {
  return _then(_ModelParameterValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ModelParameterDefinition {

 String get id; String? get displayName; List<ModelParameterValue> get values;
/// Create a copy of ModelParameterDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelParameterDefinitionCopyWith<ModelParameterDefinition> get copyWith => _$ModelParameterDefinitionCopyWithImpl<ModelParameterDefinition>(this as ModelParameterDefinition, _$identity);

  /// Serializes this ModelParameterDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelParameterDefinition&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other.values, values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,const DeepCollectionEquality().hash(values));

@override
String toString() {
  return 'ModelParameterDefinition(id: $id, displayName: $displayName, values: $values)';
}


}

/// @nodoc
abstract mixin class $ModelParameterDefinitionCopyWith<$Res>  {
  factory $ModelParameterDefinitionCopyWith(ModelParameterDefinition value, $Res Function(ModelParameterDefinition) _then) = _$ModelParameterDefinitionCopyWithImpl;
@useResult
$Res call({
 String id, String? displayName, List<ModelParameterValue> values
});




}
/// @nodoc
class _$ModelParameterDefinitionCopyWithImpl<$Res>
    implements $ModelParameterDefinitionCopyWith<$Res> {
  _$ModelParameterDefinitionCopyWithImpl(this._self, this._then);

  final ModelParameterDefinition _self;
  final $Res Function(ModelParameterDefinition) _then;

/// Create a copy of ModelParameterDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = freezed,Object? values = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<ModelParameterValue>,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelParameterDefinition].
extension ModelParameterDefinitionPatterns on ModelParameterDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelParameterDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelParameterDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelParameterDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ModelParameterDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelParameterDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ModelParameterDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? displayName,  List<ModelParameterValue> values)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelParameterDefinition() when $default != null:
return $default(_that.id,_that.displayName,_that.values);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? displayName,  List<ModelParameterValue> values)  $default,) {final _that = this;
switch (_that) {
case _ModelParameterDefinition():
return $default(_that.id,_that.displayName,_that.values);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? displayName,  List<ModelParameterValue> values)?  $default,) {final _that = this;
switch (_that) {
case _ModelParameterDefinition() when $default != null:
return $default(_that.id,_that.displayName,_that.values);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelParameterDefinition implements ModelParameterDefinition {
  const _ModelParameterDefinition({required this.id, this.displayName, final  List<ModelParameterValue> values = const []}): _values = values;
  factory _ModelParameterDefinition.fromJson(Map<String, dynamic> json) => _$ModelParameterDefinitionFromJson(json);

@override final  String id;
@override final  String? displayName;
 final  List<ModelParameterValue> _values;
@override@JsonKey() List<ModelParameterValue> get values {
  if (_values is EqualUnmodifiableListView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_values);
}


/// Create a copy of ModelParameterDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelParameterDefinitionCopyWith<_ModelParameterDefinition> get copyWith => __$ModelParameterDefinitionCopyWithImpl<_ModelParameterDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelParameterDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelParameterDefinition&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other._values, _values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,const DeepCollectionEquality().hash(_values));

@override
String toString() {
  return 'ModelParameterDefinition(id: $id, displayName: $displayName, values: $values)';
}


}

/// @nodoc
abstract mixin class _$ModelParameterDefinitionCopyWith<$Res> implements $ModelParameterDefinitionCopyWith<$Res> {
  factory _$ModelParameterDefinitionCopyWith(_ModelParameterDefinition value, $Res Function(_ModelParameterDefinition) _then) = __$ModelParameterDefinitionCopyWithImpl;
@override @useResult
$Res call({
 String id, String? displayName, List<ModelParameterValue> values
});




}
/// @nodoc
class __$ModelParameterDefinitionCopyWithImpl<$Res>
    implements _$ModelParameterDefinitionCopyWith<$Res> {
  __$ModelParameterDefinitionCopyWithImpl(this._self, this._then);

  final _ModelParameterDefinition _self;
  final $Res Function(_ModelParameterDefinition) _then;

/// Create a copy of ModelParameterDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = freezed,Object? values = null,}) {
  return _then(_ModelParameterDefinition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as List<ModelParameterValue>,
  ));
}


}


/// @nodoc
mixin _$ModelItem {

 String get id; String get displayName; String? get description; List<ModelParameterDefinition> get parameters;
/// Create a copy of ModelItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelItemCopyWith<ModelItem> get copyWith => _$ModelItemCopyWithImpl<ModelItem>(this as ModelItem, _$identity);

  /// Serializes this ModelItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelItem&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.parameters, parameters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,description,const DeepCollectionEquality().hash(parameters));

@override
String toString() {
  return 'ModelItem(id: $id, displayName: $displayName, description: $description, parameters: $parameters)';
}


}

/// @nodoc
abstract mixin class $ModelItemCopyWith<$Res>  {
  factory $ModelItemCopyWith(ModelItem value, $Res Function(ModelItem) _then) = _$ModelItemCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String? description, List<ModelParameterDefinition> parameters
});




}
/// @nodoc
class _$ModelItemCopyWithImpl<$Res>
    implements $ModelItemCopyWith<$Res> {
  _$ModelItemCopyWithImpl(this._self, this._then);

  final ModelItem _self;
  final $Res Function(ModelItem) _then;

/// Create a copy of ModelItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? description = freezed,Object? parameters = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,parameters: null == parameters ? _self.parameters : parameters // ignore: cast_nullable_to_non_nullable
as List<ModelParameterDefinition>,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelItem].
extension ModelItemPatterns on ModelItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelItem value)  $default,){
final _that = this;
switch (_that) {
case _ModelItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelItem value)?  $default,){
final _that = this;
switch (_that) {
case _ModelItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String? description,  List<ModelParameterDefinition> parameters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelItem() when $default != null:
return $default(_that.id,_that.displayName,_that.description,_that.parameters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String? description,  List<ModelParameterDefinition> parameters)  $default,) {final _that = this;
switch (_that) {
case _ModelItem():
return $default(_that.id,_that.displayName,_that.description,_that.parameters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String? description,  List<ModelParameterDefinition> parameters)?  $default,) {final _that = this;
switch (_that) {
case _ModelItem() when $default != null:
return $default(_that.id,_that.displayName,_that.description,_that.parameters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelItem implements ModelItem {
  const _ModelItem({required this.id, required this.displayName, this.description, final  List<ModelParameterDefinition> parameters = const []}): _parameters = parameters;
  factory _ModelItem.fromJson(Map<String, dynamic> json) => _$ModelItemFromJson(json);

@override final  String id;
@override final  String displayName;
@override final  String? description;
 final  List<ModelParameterDefinition> _parameters;
@override@JsonKey() List<ModelParameterDefinition> get parameters {
  if (_parameters is EqualUnmodifiableListView) return _parameters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parameters);
}


/// Create a copy of ModelItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelItemCopyWith<_ModelItem> get copyWith => __$ModelItemCopyWithImpl<_ModelItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelItem&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other._parameters, _parameters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,displayName,description,const DeepCollectionEquality().hash(_parameters));

@override
String toString() {
  return 'ModelItem(id: $id, displayName: $displayName, description: $description, parameters: $parameters)';
}


}

/// @nodoc
abstract mixin class _$ModelItemCopyWith<$Res> implements $ModelItemCopyWith<$Res> {
  factory _$ModelItemCopyWith(_ModelItem value, $Res Function(_ModelItem) _then) = __$ModelItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String? description, List<ModelParameterDefinition> parameters
});




}
/// @nodoc
class __$ModelItemCopyWithImpl<$Res>
    implements _$ModelItemCopyWith<$Res> {
  __$ModelItemCopyWithImpl(this._self, this._then);

  final _ModelItem _self;
  final $Res Function(_ModelItem) _then;

/// Create a copy of ModelItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? description = freezed,Object? parameters = null,}) {
  return _then(_ModelItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,parameters: null == parameters ? _self._parameters : parameters // ignore: cast_nullable_to_non_nullable
as List<ModelParameterDefinition>,
  ));
}


}

// dart format on
