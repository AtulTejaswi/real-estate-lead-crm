// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_event_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AuditEventResponse extends AuditEventResponse {
  @override
  final String id;
  @override
  final DateTime occurredAt;
  @override
  final AuditActor? actor;
  @override
  final String action;
  @override
  final String? entityType;
  @override
  final String? entityId;
  @override
  final String? ip;
  @override
  final String? traceId;
  @override
  final BuiltMap<String, JsonObject?>? details;

  factory _$AuditEventResponse([
    void Function(AuditEventResponseBuilder)? updates,
  ]) => (AuditEventResponseBuilder()..update(updates))._build();

  _$AuditEventResponse._({
    required this.id,
    required this.occurredAt,
    this.actor,
    required this.action,
    this.entityType,
    this.entityId,
    this.ip,
    this.traceId,
    this.details,
  }) : super._();
  @override
  AuditEventResponse rebuild(
    void Function(AuditEventResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AuditEventResponseBuilder toBuilder() =>
      AuditEventResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuditEventResponse &&
        id == other.id &&
        occurredAt == other.occurredAt &&
        actor == other.actor &&
        action == other.action &&
        entityType == other.entityType &&
        entityId == other.entityId &&
        ip == other.ip &&
        traceId == other.traceId &&
        details == other.details;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, actor.hashCode);
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, entityType.hashCode);
    _$hash = $jc(_$hash, entityId.hashCode);
    _$hash = $jc(_$hash, ip.hashCode);
    _$hash = $jc(_$hash, traceId.hashCode);
    _$hash = $jc(_$hash, details.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuditEventResponse')
          ..add('id', id)
          ..add('occurredAt', occurredAt)
          ..add('actor', actor)
          ..add('action', action)
          ..add('entityType', entityType)
          ..add('entityId', entityId)
          ..add('ip', ip)
          ..add('traceId', traceId)
          ..add('details', details))
        .toString();
  }
}

class AuditEventResponseBuilder
    implements Builder<AuditEventResponse, AuditEventResponseBuilder> {
  _$AuditEventResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  AuditActorBuilder? _actor;
  AuditActorBuilder get actor => _$this._actor ??= AuditActorBuilder();
  set actor(AuditActorBuilder? actor) => _$this._actor = actor;

  String? _action;
  String? get action => _$this._action;
  set action(String? action) => _$this._action = action;

  String? _entityType;
  String? get entityType => _$this._entityType;
  set entityType(String? entityType) => _$this._entityType = entityType;

  String? _entityId;
  String? get entityId => _$this._entityId;
  set entityId(String? entityId) => _$this._entityId = entityId;

  String? _ip;
  String? get ip => _$this._ip;
  set ip(String? ip) => _$this._ip = ip;

  String? _traceId;
  String? get traceId => _$this._traceId;
  set traceId(String? traceId) => _$this._traceId = traceId;

  MapBuilder<String, JsonObject?>? _details;
  MapBuilder<String, JsonObject?> get details =>
      _$this._details ??= MapBuilder<String, JsonObject?>();
  set details(MapBuilder<String, JsonObject?>? details) =>
      _$this._details = details;

  AuditEventResponseBuilder() {
    AuditEventResponse._defaults(this);
  }

  AuditEventResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _occurredAt = $v.occurredAt;
      _actor = $v.actor?.toBuilder();
      _action = $v.action;
      _entityType = $v.entityType;
      _entityId = $v.entityId;
      _ip = $v.ip;
      _traceId = $v.traceId;
      _details = $v.details?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuditEventResponse other) {
    _$v = other as _$AuditEventResponse;
  }

  @override
  void update(void Function(AuditEventResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuditEventResponse build() => _build();

  _$AuditEventResponse _build() {
    _$AuditEventResponse _$result;
    try {
      _$result =
          _$v ??
          _$AuditEventResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'AuditEventResponse',
              'id',
            ),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt,
              r'AuditEventResponse',
              'occurredAt',
            ),
            actor: _actor?.build(),
            action: BuiltValueNullFieldError.checkNotNull(
              action,
              r'AuditEventResponse',
              'action',
            ),
            entityType: entityType,
            entityId: entityId,
            ip: ip,
            traceId: traceId,
            details: _details?.build(),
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
          r'AuditEventResponse',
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
