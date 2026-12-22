// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActivityResponseTypeEnum _$activityResponseTypeEnum_CREATED =
    const ActivityResponseTypeEnum._('CREATED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_ASSIGNED =
    const ActivityResponseTypeEnum._('ASSIGNED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_CONTACT_LOGGED =
    const ActivityResponseTypeEnum._('CONTACT_LOGGED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_NOTE =
    const ActivityResponseTypeEnum._('NOTE');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_NOTE_CORRECTED =
    const ActivityResponseTypeEnum._('NOTE_CORRECTED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_STAGE_CHANGED =
    const ActivityResponseTypeEnum._('STAGE_CHANGED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_FOLLOW_UP_CREATED =
    const ActivityResponseTypeEnum._('FOLLOW_UP_CREATED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_FOLLOW_UP_COMPLETED =
    const ActivityResponseTypeEnum._('FOLLOW_UP_COMPLETED');
const ActivityResponseTypeEnum
_$activityResponseTypeEnum_FOLLOW_UP_RESCHEDULED =
    const ActivityResponseTypeEnum._('FOLLOW_UP_RESCHEDULED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_FOLLOW_UP_CANCELLED =
    const ActivityResponseTypeEnum._('FOLLOW_UP_CANCELLED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_VISIT_SCHEDULED =
    const ActivityResponseTypeEnum._('VISIT_SCHEDULED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_VISIT_OUTCOME =
    const ActivityResponseTypeEnum._('VISIT_OUTCOME');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_ATTACHMENT_ADDED =
    const ActivityResponseTypeEnum._('ATTACHMENT_ADDED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_CONSENT_CHANGED =
    const ActivityResponseTypeEnum._('CONSENT_CHANGED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_DUPLICATE_MERGED =
    const ActivityResponseTypeEnum._('DUPLICATE_MERGED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_REOPENED =
    const ActivityResponseTypeEnum._('REOPENED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_ARCHIVED =
    const ActivityResponseTypeEnum._('ARCHIVED');
const ActivityResponseTypeEnum _$activityResponseTypeEnum_RESTORED =
    const ActivityResponseTypeEnum._('RESTORED');

ActivityResponseTypeEnum _$activityResponseTypeEnumValueOf(String name) {
  switch (name) {
    case 'CREATED':
      return _$activityResponseTypeEnum_CREATED;
    case 'ASSIGNED':
      return _$activityResponseTypeEnum_ASSIGNED;
    case 'CONTACT_LOGGED':
      return _$activityResponseTypeEnum_CONTACT_LOGGED;
    case 'NOTE':
      return _$activityResponseTypeEnum_NOTE;
    case 'NOTE_CORRECTED':
      return _$activityResponseTypeEnum_NOTE_CORRECTED;
    case 'STAGE_CHANGED':
      return _$activityResponseTypeEnum_STAGE_CHANGED;
    case 'FOLLOW_UP_CREATED':
      return _$activityResponseTypeEnum_FOLLOW_UP_CREATED;
    case 'FOLLOW_UP_COMPLETED':
      return _$activityResponseTypeEnum_FOLLOW_UP_COMPLETED;
    case 'FOLLOW_UP_RESCHEDULED':
      return _$activityResponseTypeEnum_FOLLOW_UP_RESCHEDULED;
    case 'FOLLOW_UP_CANCELLED':
      return _$activityResponseTypeEnum_FOLLOW_UP_CANCELLED;
    case 'VISIT_SCHEDULED':
      return _$activityResponseTypeEnum_VISIT_SCHEDULED;
    case 'VISIT_OUTCOME':
      return _$activityResponseTypeEnum_VISIT_OUTCOME;
    case 'ATTACHMENT_ADDED':
      return _$activityResponseTypeEnum_ATTACHMENT_ADDED;
    case 'CONSENT_CHANGED':
      return _$activityResponseTypeEnum_CONSENT_CHANGED;
    case 'DUPLICATE_MERGED':
      return _$activityResponseTypeEnum_DUPLICATE_MERGED;
    case 'REOPENED':
      return _$activityResponseTypeEnum_REOPENED;
    case 'ARCHIVED':
      return _$activityResponseTypeEnum_ARCHIVED;
    case 'RESTORED':
      return _$activityResponseTypeEnum_RESTORED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActivityResponseTypeEnum> _$activityResponseTypeEnumValues =
    BuiltSet<ActivityResponseTypeEnum>(const <ActivityResponseTypeEnum>[
      _$activityResponseTypeEnum_CREATED,
      _$activityResponseTypeEnum_ASSIGNED,
      _$activityResponseTypeEnum_CONTACT_LOGGED,
      _$activityResponseTypeEnum_NOTE,
      _$activityResponseTypeEnum_NOTE_CORRECTED,
      _$activityResponseTypeEnum_STAGE_CHANGED,
      _$activityResponseTypeEnum_FOLLOW_UP_CREATED,
      _$activityResponseTypeEnum_FOLLOW_UP_COMPLETED,
      _$activityResponseTypeEnum_FOLLOW_UP_RESCHEDULED,
      _$activityResponseTypeEnum_FOLLOW_UP_CANCELLED,
      _$activityResponseTypeEnum_VISIT_SCHEDULED,
      _$activityResponseTypeEnum_VISIT_OUTCOME,
      _$activityResponseTypeEnum_ATTACHMENT_ADDED,
      _$activityResponseTypeEnum_CONSENT_CHANGED,
      _$activityResponseTypeEnum_DUPLICATE_MERGED,
      _$activityResponseTypeEnum_REOPENED,
      _$activityResponseTypeEnum_ARCHIVED,
      _$activityResponseTypeEnum_RESTORED,
    ]);

Serializer<ActivityResponseTypeEnum> _$activityResponseTypeEnumSerializer =
    _$ActivityResponseTypeEnumSerializer();

class _$ActivityResponseTypeEnumSerializer
    implements PrimitiveSerializer<ActivityResponseTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CREATED': 'CREATED',
    'ASSIGNED': 'ASSIGNED',
    'CONTACT_LOGGED': 'CONTACT_LOGGED',
    'NOTE': 'NOTE',
    'NOTE_CORRECTED': 'NOTE_CORRECTED',
    'STAGE_CHANGED': 'STAGE_CHANGED',
    'FOLLOW_UP_CREATED': 'FOLLOW_UP_CREATED',
    'FOLLOW_UP_COMPLETED': 'FOLLOW_UP_COMPLETED',
    'FOLLOW_UP_RESCHEDULED': 'FOLLOW_UP_RESCHEDULED',
    'FOLLOW_UP_CANCELLED': 'FOLLOW_UP_CANCELLED',
    'VISIT_SCHEDULED': 'VISIT_SCHEDULED',
    'VISIT_OUTCOME': 'VISIT_OUTCOME',
    'ATTACHMENT_ADDED': 'ATTACHMENT_ADDED',
    'CONSENT_CHANGED': 'CONSENT_CHANGED',
    'DUPLICATE_MERGED': 'DUPLICATE_MERGED',
    'REOPENED': 'REOPENED',
    'ARCHIVED': 'ARCHIVED',
    'RESTORED': 'RESTORED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CREATED': 'CREATED',
    'ASSIGNED': 'ASSIGNED',
    'CONTACT_LOGGED': 'CONTACT_LOGGED',
    'NOTE': 'NOTE',
    'NOTE_CORRECTED': 'NOTE_CORRECTED',
    'STAGE_CHANGED': 'STAGE_CHANGED',
    'FOLLOW_UP_CREATED': 'FOLLOW_UP_CREATED',
    'FOLLOW_UP_COMPLETED': 'FOLLOW_UP_COMPLETED',
    'FOLLOW_UP_RESCHEDULED': 'FOLLOW_UP_RESCHEDULED',
    'FOLLOW_UP_CANCELLED': 'FOLLOW_UP_CANCELLED',
    'VISIT_SCHEDULED': 'VISIT_SCHEDULED',
    'VISIT_OUTCOME': 'VISIT_OUTCOME',
    'ATTACHMENT_ADDED': 'ATTACHMENT_ADDED',
    'CONSENT_CHANGED': 'CONSENT_CHANGED',
    'DUPLICATE_MERGED': 'DUPLICATE_MERGED',
    'REOPENED': 'REOPENED',
    'ARCHIVED': 'ARCHIVED',
    'RESTORED': 'RESTORED',
  };

  @override
  final Iterable<Type> types = const <Type>[ActivityResponseTypeEnum];
  @override
  final String wireName = 'ActivityResponseTypeEnum';

  @override
  Object serialize(
    Serializers serializers,
    ActivityResponseTypeEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  ActivityResponseTypeEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => ActivityResponseTypeEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$ActivityResponse extends ActivityResponse {
  @override
  final String id;
  @override
  final ActivityResponseTypeEnum type;
  @override
  final UserRef? actor;
  @override
  final DateTime occurredAt;
  @override
  final String summary;
  @override
  final BuiltMap<String, JsonObject?>? details;
  @override
  final String? priorActivityId;

  factory _$ActivityResponse([
    void Function(ActivityResponseBuilder)? updates,
  ]) => (ActivityResponseBuilder()..update(updates))._build();

  _$ActivityResponse._({
    required this.id,
    required this.type,
    this.actor,
    required this.occurredAt,
    required this.summary,
    this.details,
    this.priorActivityId,
  }) : super._();
  @override
  ActivityResponse rebuild(void Function(ActivityResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ActivityResponseBuilder toBuilder() =>
      ActivityResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ActivityResponse &&
        id == other.id &&
        type == other.type &&
        actor == other.actor &&
        occurredAt == other.occurredAt &&
        summary == other.summary &&
        details == other.details &&
        priorActivityId == other.priorActivityId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, actor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, summary.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jc(_$hash, priorActivityId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ActivityResponse')
          ..add('id', id)
          ..add('type', type)
          ..add('actor', actor)
          ..add('occurredAt', occurredAt)
          ..add('summary', summary)
          ..add('details', details)
          ..add('priorActivityId', priorActivityId))
        .toString();
  }
}

class ActivityResponseBuilder
    implements Builder<ActivityResponse, ActivityResponseBuilder> {
  _$ActivityResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ActivityResponseTypeEnum? _type;
  ActivityResponseTypeEnum? get type => _$this._type;
  set type(ActivityResponseTypeEnum? type) => _$this._type = type;

  UserRefBuilder? _actor;
  UserRefBuilder get actor => _$this._actor ??= UserRefBuilder();
  set actor(UserRefBuilder? actor) => _$this._actor = actor;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _summary;
  String? get summary => _$this._summary;
  set summary(String? summary) => _$this._summary = summary;

  MapBuilder<String, JsonObject?>? _details;
  MapBuilder<String, JsonObject?> get details =>
      _$this._details ??= MapBuilder<String, JsonObject?>();
  set details(MapBuilder<String, JsonObject?>? details) =>
      _$this._details = details;

  String? _priorActivityId;
  String? get priorActivityId => _$this._priorActivityId;
  set priorActivityId(String? priorActivityId) =>
      _$this._priorActivityId = priorActivityId;

  ActivityResponseBuilder() {
    ActivityResponse._defaults(this);
  }

  ActivityResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _actor = $v.actor?.toBuilder();
      _occurredAt = $v.occurredAt;
      _summary = $v.summary;
      _details = $v.details?.toBuilder();
      _priorActivityId = $v.priorActivityId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ActivityResponse other) {
    _$v = other as _$ActivityResponse;
  }

  @override
  void update(void Function(ActivityResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ActivityResponse build() => _build();

  _$ActivityResponse _build() {
    _$ActivityResponse _$result;
    try {
      _$result =
          _$v ??
          _$ActivityResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'ActivityResponse',
              'id',
            ),
            type: BuiltValueNullFieldError.checkNotNull(
              type,
              r'ActivityResponse',
              'type',
            ),
            actor: _actor?.build(),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt,
              r'ActivityResponse',
              'occurredAt',
            ),
            summary: BuiltValueNullFieldError.checkNotNull(
              summary,
              r'ActivityResponse',
              'summary',
            ),
            details: _details?.build(),
            priorActivityId: priorActivityId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'actor';
        _actor?.build();

        _$failedField = 'details';
        _details?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ActivityResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
